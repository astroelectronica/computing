/*
 * pc_system_monitor_lcd.c
 * ============================================================================
 * Shows the real-time status of a PC (CPU, RAM, disk, network, temperature,
 * battery, uptime, ...) on the 16x2 LCD of an Explorer 16/32 development board
 * with a PIC24FJ1024GB610 PIM.
 *
 *   PC (Python + psutil) --USB--> MCP2221A (J40) --> UART2 --> PIC24FJ1024GB610
 *
 * The PC runs "send_system_stats.py", which sends one ASCII line per second:
 *
 *   $PCSTAT,cpu,ram,ram_used_mb,ram_total_mb,disk,down_kBps,up_kBps,temp_c,
 *           batt,plugged,uptime_s,freq_mhz,procs*HH\r\n
 *
 * (HH = XOR checksum of the characters between '$' and '*', in hexadecimal.)
 * After every valid frame the board answers "OK\r\n".
 *
 * ---------------------------------------------------------------------------
 * HARDWARE SETUP
 *   - PIC24FJ1024GB610 PIM installed on the Explorer 16/32 board.
 *   - Jumpers J37 and J38 capped (connect the MCP2221A to the PIM UART).
 *   - USB Type-C (PKOB) cable: power + programming/debugging.
 *   - USB micro-B cable on J40: serial link with the PC (MCP2221A).
 *
 * PIN USAGE (PIM pin = MCU pin on the 100-pin TQFP)
 *   UART2 RX  : RP10 / RF4  (PIM pin 49, net P49_RXB)  <- MCP2221A TX
 *   UART2 TX  : RP17 / RF5  (PIM pin 50, net P50_TXB)  -> MCP2221A RX
 *   LCD D0-D7 : RE0-RE7     (PIM pins 93,94,98,99,100,3,4,5)
 *   LCD RS    : RB15        (PIM pin 44)
 *   LCD E     : RD4         (PIM pin 81)
 *   LCD R/W   : RD5         (PIM pin 82)  (driven low: write only)
 *   LEDs D3-D10 : RA0-RA7   (CPU load bar)
 *   Buttons   : S3 = RD6 (next page), S4 = RD13 (previous page),
 *               S6 = RD7 (auto-rotation on/off)
 *
 *   IMPORTANT: check the UART pins against the "PIC24FJ1024GB610 PIM
 *   Information Sheet" for your PIM revision. If your board routes the
 *   MCP2221A to other remappable pins, change the PPS lines in uart_init().
 *
 * BUILD
 *   MPLAB X IDE + XC16 compiler. Create a standalone project for the device
 *   PIC24FJ1024GB610, add this single file and build. No MCC / Harmony needed.
 *   The configuration bits are set with the "#pragma config" lines below
 *   (if your XC16 version complains about a name, open
 *   Window > Target Memory Views > Configuration Bits and generate the code).
 *
 * CLOCK
 *   Internal FRC oscillator (8 MHz) without PLL -> FCY = 4 MHz.
 *   UART: 9600 baud, 8N1 (BRGH = 1). Must match the Python script.
 * ============================================================================
 */

#define FCY 4000000UL            /* instruction clock (needed by libpic30.h delays) */

/* ---- Configuration bits ---- */
#pragma config FNOSC = FRC       /* Fast RC oscillator, no PLL                       */
#pragma config POSCMD = NONE     /* Primary oscillator disabled                      */
#pragma config IOL1WAY = OFF     /* Peripheral pin select can be reconfigured        */
#pragma config FWDTEN = OFF      /* Watchdog timer disabled                          */
#pragma config JTAGEN = OFF      /* JTAG disabled (RA0-RA5 are used for the LEDs)    */

#include <xc.h>
#include <libpic30.h>
#include <stdint.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* ============================================================================
 * User settings
 * ========================================================================== */
#define BAUD_RATE          9600UL    /* UART speed                                  */
#define LINK_TIMEOUT_MS    5000UL    /* no frame for this long -> "link lost"       */
#define PAGE_PERIOD_MS     3000UL    /* time each page stays on the LCD             */
#define LCD_REFRESH_MS     250UL     /* the LCD is rewritten at least this often    */
#define NUM_PAGES          5

/* ============================================================================
 * LCD pins (HD44780-compatible 16x2 module, 8-bit mode, bit-banged GPIO)
 * ========================================================================== */
#define LCD_RS   LATBbits.LATB15
#define LCD_E    LATDbits.LATD4
#define LCD_RW   LATDbits.LATD5

/* ============================================================================
 * Data received from the PC
 * ========================================================================== */
enum {
    F_CPU = 0, F_RAM, F_RAM_USED_MB, F_RAM_TOTAL_MB, F_DISK,
    F_DOWN_KBPS, F_UP_KBPS, F_TEMP_C, F_BATT, F_PLUGGED,
    F_UPTIME_S, F_FREQ_MHZ, F_PROCS,
    NUM_FIELDS
};

static long g_stats[NUM_FIELDS];          /* last valid values                */
static bool g_link_ok = false;            /* true while frames keep arriving  */
static uint32_t g_last_rx_ms = 0;         /* time of the last valid frame     */
static uint32_t g_frames_ok = 0;
static uint32_t g_frames_bad = 0;

/* ============================================================================
 * Millisecond tick (Timer1)
 * ========================================================================== */
static volatile uint32_t g_ms = 0;

void __attribute__((interrupt, no_auto_psv)) _T1Interrupt(void)
{
    IFS0bits.T1IF = 0;
    g_ms++;
}

static uint32_t millis(void)
{
    uint32_t a, b;
    do {                       /* 32-bit read is not atomic on a 16-bit CPU */
        a = g_ms;
        b = g_ms;
    } while (a != b);
    return a;
}

static void timer1_init(void)
{
    T1CON = 0;
    TMR1 = 0;
    T1CONbits.TCKPS = 1;       /* prescaler 1:8 -> 500 kHz              */
    PR1 = 499;                 /* 500 counts -> 1 ms                    */
    IFS0bits.T1IF = 0;
    IEC0bits.T1IE = 1;
    T1CONbits.TON = 1;
}

/* ============================================================================
 * UART2 (connected to the MCP2221A USB-UART bridge)
 * ========================================================================== */
#define RX_BUF_SIZE 256                   /* must be a power of two */
static volatile uint8_t  g_rx_buf[RX_BUF_SIZE];
static volatile uint16_t g_rx_head = 0;
static volatile uint16_t g_rx_tail = 0;

void __attribute__((interrupt, no_auto_psv)) _U2RXInterrupt(void)
{
    IFS1bits.U2RXIF = 0;
    while (U2STAbits.URXDA) {
        uint8_t c = (uint8_t)U2RXREG;
        uint16_t next = (uint16_t)((g_rx_head + 1) & (RX_BUF_SIZE - 1));
        if (next != g_rx_tail) {          /* drop the byte if the buffer is full */
            g_rx_buf[g_rx_head] = c;
            g_rx_head = next;
        }
    }
    if (U2STAbits.OERR) {
        U2STAbits.OERR = 0;               /* clear the overrun error */
    }
}

static void uart_init(void)
{
    TRISFbits.TRISF4 = 1;                 /* RF4 / RP10: UART2 RX (input)  */
    TRISFbits.TRISF5 = 0;                 /* RF5 / RP17: UART2 TX (output) */

    /* Peripheral Pin Select: unlock, map, lock */
    __builtin_write_OSCCONL(OSCCON & 0xBF);
    RPINR19bits.U2RXR = 10;               /* U2RX <- RP10 (PIM pin 49) */
    RPOR8bits.RP17R   = 5;                /* RP17 -> U2TX (function 5) (PIM pin 50) */
    __builtin_write_OSCCONL(OSCCON | 0x40);

    U2MODE = 0;
    U2STA  = 0;
    U2MODEbits.BRGH = 1;                  /* high-speed baud generator (divide by 4) */
    U2BRG = (uint16_t)((FCY / (4UL * BAUD_RATE)) - 1UL);   /* = 103 for 9600 baud */
    U2MODEbits.UARTEN = 1;
    U2STAbits.UTXEN = 1;

    IFS1bits.U2RXIF = 0;
    IEC1bits.U2RXIE = 1;                  /* interrupt for every received byte */
}

static void uart_putc(char c)
{
    while (U2STAbits.UTXBF) { }           /* wait while the TX FIFO is full */
    U2TXREG = (uint8_t)c;
}

static void uart_puts(const char *s)
{
    while (*s) {
        uart_putc(*s++);
    }
}

/* ============================================================================
 * 16x2 character LCD (Truly TSB1G7000-E, HD44780 compatible)
 * Written with plain GPIO (8-bit mode), write-only (R/W held low).
 * ========================================================================== */
static void lcd_write(uint8_t rs, uint8_t value)
{
    LCD_RS = rs;
    LCD_RW = 0;
    LATE = (uint16_t)((LATE & 0xFF00) | value);   /* D0-D7 = RE0-RE7 */
    Nop(); Nop();                                 /* data setup time  */
    LCD_E = 1;
    Nop(); Nop(); Nop(); Nop();                   /* E pulse ~1 us    */
    LCD_E = 0;
    __delay_us(50);                               /* instruction time */
}

static void lcd_cmd(uint8_t cmd)
{
    lcd_write(0, cmd);
    if (cmd <= 0x03) {                            /* clear / home need ~1.6 ms */
        __delay_ms(2);
    }
}

static void lcd_data(char c)
{
    lcd_write(1, (uint8_t)c);
}

static void lcd_init(void)
{
    TRISE &= 0xFF00;                              /* RE0-RE7 outputs (data bus) */
    ANSB  &= (uint16_t)~(1u << 15);               /* RB15 digital (it is AN15)  */
    TRISBbits.TRISB15 = 0;                        /* RS */
    TRISDbits.TRISD4  = 0;                        /* E  */
    TRISDbits.TRISD5  = 0;                        /* R/W */
    LCD_E = 0;
    LCD_RW = 0;
    LCD_RS = 0;

    __delay_ms(60);                               /* power-up time of the LCD  */
    lcd_cmd(0x38);  __delay_ms(5);                /* function set: 8-bit, 2 lines, 5x8 font */
    lcd_cmd(0x38);  __delay_us(200);
    lcd_cmd(0x38);
    lcd_cmd(0x38);
    lcd_cmd(0x08);                                /* display off          */
    lcd_cmd(0x01);                                /* clear display        */
    lcd_cmd(0x06);                                /* entry mode: increment, no shift */
    lcd_cmd(0x0C);                                /* display on, cursor off */
}

/* Writes a string on a row, padded with spaces / truncated to 16 characters */
static void lcd_print_line(uint8_t row, const char *s)
{
    lcd_cmd(row ? 0xC0 : 0x80);                   /* DDRAM address of the row */
    for (uint8_t i = 0; i < 16; i++) {
        char c = ' ';
        if (*s) {
            c = *s++;
        }
        lcd_data(c);
    }
}

/* ============================================================================
 * Board I/O: LEDs and push buttons
 * ========================================================================== */
#define BTN_S3_MASK   (1u << 6)       /* RD6  */
#define BTN_S6_MASK   (1u << 7)       /* RD7  */
#define BTN_S4_MASK   (1u << 13)      /* RD13 */
#define BTN_ALL_MASK  (BTN_S3_MASK | BTN_S4_MASK | BTN_S6_MASK)

static void board_io_init(void)
{
    CLKDIVbits.RCDIV = 0;                     /* FRC divided by 1 -> 8 MHz (FCY = 4 MHz) */

    ANSA &= (uint16_t)~((1u << 6) | (1u << 7));   /* RA6 / RA7 are analog by default */
    TRISA &= 0xFF00;                          /* RA0-RA7 outputs: LEDs D3-D10 */
    LATA  &= 0xFF00;

    TRISD |= BTN_ALL_MASK;                    /* buttons are inputs  */
    CNPUD |= BTN_ALL_MASK;                    /* internal pull-ups   */
}

static void update_leds(uint32_t now)
{
    uint16_t pattern;

    if (!g_link_ok) {
        pattern = (now & 0x200UL) ? 0x81 : 0x00;      /* blink the two outer LEDs */
    } else {
        long cpu = g_stats[F_CPU];
        if (cpu < 0)   cpu = 0;
        if (cpu > 100) cpu = 100;
        uint8_t n = (uint8_t)((cpu * 8L + 50L) / 100L);   /* 0..8 LEDs lit */
        pattern = (n >= 8) ? 0xFF : (uint16_t)((1u << n) - 1u);
    }
    LATA = (uint16_t)((LATA & 0xFF00) | pattern);
}

/* ============================================================================
 * Frame parser:  $PCSTAT,v1,...,v13*HH
 * ========================================================================== */
static bool parse_frame(char *line)
{
    static const char header[] = "$PCSTAT,";
    long values[NUM_FIELDS];

    if (strncmp(line, header, sizeof(header) - 1) != 0) {
        return false;
    }
    char *star = strchr(line, '*');
    if (star == NULL) {
        return false;
    }

    /* Checksum: XOR of everything between '$' and '*' */
    uint8_t cs = 0;
    for (const char *p = line + 1; p < star; p++) {
        cs ^= (uint8_t)*p;
    }
    char *end;
    unsigned long rx_cs = strtoul(star + 1, &end, 16);
    if (end == star + 1 || rx_cs != cs) {
        return false;
    }

    /* Numeric fields */
    *star = '\0';
    char *p = line + sizeof(header) - 1;
    for (uint8_t i = 0; i < NUM_FIELDS; i++) {
        values[i] = strtol(p, &end, 10);
        if (end == p) {
            return false;
        }
        if (i < NUM_FIELDS - 1) {
            if (*end != ',') {
                return false;
            }
            p = end + 1;
        } else if (*end != '\0') {
            return false;
        }
    }

    memcpy(g_stats, values, sizeof(g_stats));
    return true;
}

/* Collects bytes into lines; called for every byte received */
#define LINE_MAX_LEN 120
static void feed_byte(uint8_t c)
{
    static char line[LINE_MAX_LEN];
    static uint8_t len = 0;

    if (c == '$') {                          /* start of a new frame */
        len = 0;
        line[len++] = '$';
    } else if (c == '\n' || c == '\r') {     /* end of the frame */
        if (len > 0) {
            line[len] = '\0';
            len = 0;
            if (parse_frame(line)) {
                g_frames_ok++;
                g_link_ok = true;
                g_last_rx_ms = millis();
                uart_puts("OK\r\n");         /* acknowledge to the PC */
            } else {
                g_frames_bad++;
            }
        }
    } else if (len > 0) {
        if (len < LINE_MAX_LEN - 1) {
            line[len++] = (char)c;
        } else {
            len = 0;                         /* line too long: discard */
        }
    }
}

/* ============================================================================
 * LCD pages
 * ========================================================================== */
static void fmt_rate(char *out, size_t n, long kbps)
{
    if (kbps < 0) {
        kbps = 0;
    }
    if (kbps < 10000L) {
        snprintf(out, n, "%4ld kB/s", kbps);
    } else {
        long tenths = kbps / 100L;           /* tenths of MB/s */
        snprintf(out, n, "%3ld.%ld MB/s", tenths / 10L, tenths % 10L);
    }
}

/* Builds the two LCD lines of a page (each buffer must hold at least 24 bytes) */
static void render_page(uint8_t page, char *l1, char *l2)
{
    const size_t N = 24;
    char rate[16];

    switch (page) {
    case 0:   /* CPU, RAM, disk, battery */
        snprintf(l1, N, "CPU%3ld%% RAM%3ld%%", g_stats[F_CPU], g_stats[F_RAM]);
        if (g_stats[F_BATT] >= 0) {
            snprintf(l2, N, "DSK%3ld%% BAT%3ld%%", g_stats[F_DISK], g_stats[F_BATT]);
        } else {
            snprintf(l2, N, "DSK%3ld%% BAT ---", g_stats[F_DISK]);
        }
        break;

    case 1:   /* network */
        fmt_rate(rate, sizeof(rate), g_stats[F_DOWN_KBPS]);
        snprintf(l1, N, "Down: %s", rate);
        fmt_rate(rate, sizeof(rate), g_stats[F_UP_KBPS]);
        snprintf(l2, N, "Up:   %s", rate);
        break;

    case 2:   /* temperature and frequency */
        if (g_stats[F_TEMP_C] >= 0) {
            snprintf(l1, N, "CPU Temp:%3ld\337C", g_stats[F_TEMP_C]);   /* \337 = degree sign */
        } else {
            snprintf(l1, N, "CPU Temp: N/A");
        }
        if (g_stats[F_FREQ_MHZ] > 0) {
            snprintf(l2, N, "Freq:%5ld MHz", g_stats[F_FREQ_MHZ]);
        } else {
            snprintf(l2, N, "Freq: N/A");
        }
        break;

    case 3: { /* uptime and power */
        long up = g_stats[F_UPTIME_S];
        if (up < 0) up = 0;
        snprintf(l1, N, "Up %ldd %02ldh %02ldm",
                 up / 86400L, (up % 86400L) / 3600L, (up % 3600L) / 60L);
        if (g_stats[F_BATT] < 0) {
            snprintf(l2, N, "No battery");
        } else {
            snprintf(l2, N, "Bat%3ld%% %s", g_stats[F_BATT],
                     (g_stats[F_PLUGGED] == 0) ? "Battery" : "AC power");
        }
        break;
    }

    default:  /* RAM details and processes */
        snprintf(l1, N, "RAM%5ld/%5ldMB", g_stats[F_RAM_USED_MB], g_stats[F_RAM_TOTAL_MB]);
        snprintf(l2, N, "Processes:%5ld", g_stats[F_PROCS]);
        break;
    }
}

/* ============================================================================
 * Push buttons (polled every 20 ms, active low, falling edge)
 * ========================================================================== */
static uint8_t g_page = 0;
static bool g_auto_rotate = true;
static uint32_t g_page_since_ms = 0;
static bool g_redraw = true;

static void buttons_poll(uint32_t now)
{
    static uint32_t last_poll = 0;
    static uint16_t prev = BTN_ALL_MASK;     /* idle state = all released (high) */

    if (now - last_poll < 20UL) {
        return;
    }
    last_poll = now;

    uint16_t cur = (uint16_t)(PORTD & BTN_ALL_MASK);
    uint16_t pressed = (uint16_t)(prev & ~cur);   /* bits that went 1 -> 0 */
    prev = cur;

    if (pressed & BTN_S3_MASK) {                  /* S3: next page */
        g_page = (uint8_t)((g_page + 1) % NUM_PAGES);
        g_page_since_ms = now;
        g_redraw = true;
    }
    if (pressed & BTN_S4_MASK) {                  /* S4: previous page */
        g_page = (uint8_t)((g_page + NUM_PAGES - 1) % NUM_PAGES);
        g_page_since_ms = now;
        g_redraw = true;
    }
    if (pressed & BTN_S6_MASK) {                  /* S6: auto-rotation on/off */
        g_auto_rotate = !g_auto_rotate;
        g_page_since_ms = now;
    }
}

/* ============================================================================
 * Main program
 * ========================================================================== */
int main(void)
{
    char l1[24], l2[24];
    uint32_t last_lcd_ms = 0;

    board_io_init();
    lcd_init();
    lcd_print_line(0, "PC Sys Monitor");
    lcd_print_line(1, "Starting...");

    timer1_init();
    uart_init();
    uart_puts("\r\nPC System Monitor ready\r\n");
    __delay_ms(500);

    for (;;) {
        uint32_t now = millis();

        /* 1) Process the bytes received from the PC */
        while (g_rx_tail != g_rx_head) {
            uint8_t c = g_rx_buf[g_rx_tail];
            g_rx_tail = (uint16_t)((g_rx_tail + 1) & (RX_BUF_SIZE - 1));
            feed_byte(c);
            now = millis();
        }

        /* 2) Link supervision */
        if (g_link_ok && (now - g_last_rx_ms) > LINK_TIMEOUT_MS) {
            g_link_ok = false;
            g_redraw = true;
        }

        /* 3) Buttons and automatic page rotation */
        buttons_poll(now);
        if (g_link_ok && g_auto_rotate && (now - g_page_since_ms) >= PAGE_PERIOD_MS) {
            g_page = (uint8_t)((g_page + 1) % NUM_PAGES);
            g_page_since_ms = now;
            g_redraw = true;
        }

        /* 4) LEDs */
        update_leds(now);

        /* 5) LCD refresh */
        if (g_redraw || (now - last_lcd_ms) >= LCD_REFRESH_MS) {
            if (g_link_ok) {
                render_page(g_page, l1, l2);
            } else if (g_frames_ok == 0) {
                snprintf(l1, sizeof(l1), "PC Sys Monitor");
                snprintf(l2, sizeof(l2), "Waiting for PC..");
            } else {
                snprintf(l1, sizeof(l1), "No data from PC");
                snprintf(l2, sizeof(l2), "Check USB/script");
            }
            lcd_print_line(0, l1);
            lcd_print_line(1, l2);
            last_lcd_ms = now;
            g_redraw = false;
        }
    }
    return 0;
}
