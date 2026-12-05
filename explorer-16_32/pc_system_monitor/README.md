# PC System Monitor for Explorer 16/32 (PIC24FJ1024GB610)

Displays the real-time status of a PC (CPU, RAM, disk, network, temperature, battery, uptime…) on the **16x2 character LCD** of a Microchip **Explorer 16/32** development board equipped with a **PIC24FJ1024GB610 PIM**. The 8 on-board LEDs work as a CPU-load bar graph and three push buttons let you navigate the information pages.

```
 PC (Python + psutil)
        │  one ASCII frame per second
        ▼
   USB micro-B (J40)
        │
   MCP2221A  (USB ⇄ UART bridge, CDC serial port on the PC)
        │  UART2, 9600 baud, 8N1
        ▼
   PIC24FJ1024GB610 ──► 16x2 LCD (8-bit, bit-banged)
        │            ──► 8 LEDs (CPU load bar)
        └── ACK "OK\r\n" back to the PC after each valid frame
```

---

## Table of contents

1. [Repository contents](#1-repository-contents)
2. [Requirements](#2-requirements)
3. [Quick start](#3-quick-start)
4. [Serial protocol](#4-serial-protocol)
5. [PC side: `send_system_stats.py`](#5-pc-side-send_system_statspy)
6. [Firmware: `pc_system_monitor_lcd.c`](#6-firmware-pc_system_monitor_lcdc)
7. [User interface (LCD, LEDs, buttons)](#7-user-interface-lcd-leds-buttons)
8. [Troubleshooting](#8-troubleshooting)
9. [Limitations](#9-limitations)
10. [Known issues found during code review](#10-known-issues-found-during-code-review)
11. [Proposed improvements for the next version](#11-proposed-improvements-for-the-next-version)
12. [License](#12-license)

---

## 1. Repository contents

| File | Description |
|------|-------------|
| `pc_system_monitor_lcd.c` | Single-file firmware for the PIC24FJ1024GB610 (XC16). Receives and validates frames, drives the LCD, LEDs and buttons. |
| `send_system_stats.py` | PC-side script. Reads system metrics with `psutil` and sends them over the serial port once per second. |
| `requirements.txt` | Python dependencies (`psutil`, `pyserial`). |
| `README.md` | This document. |

---

## 2. Requirements

### Hardware

- Microchip **Explorer 16/32** development board.
- **PIC24FJ1024GB610 PIM** installed on the board.
- Jumpers **J37** and **J38** fitted, so the MCP2221A is connected to the PIM UART (see the header of the C file and the board user guide).
- **USB Type-C** cable (PKOB, on-board programmer/debugger): power, programming and debugging.
- **USB micro-B** cable on **J40**: serial link between the PC and the MCP2221A.
- The 16x2 HD44780-compatible LCD supplied with the board (Truly TSB1G7000-E).

### Firmware toolchain

- **MPLAB X IDE** and the **XC16** compiler.
- Create a standalone project for the device `PIC24FJ1024GB610`, add `pc_system_monitor_lcd.c` and build. No MCC or Harmony is needed.
- If your XC16 version complains about a `#pragma config` name, open *Window → Target Memory Views → Configuration Bits* and regenerate the pragmas.

### PC software

- **Python 3.7 or newer** (the script uses f-strings and `argparse`).
- Python packages (see `requirements.txt`):
  - `psutil >= 5.9.0`: system metrics.
  - `pyserial >= 3.5`: serial communication.
- Operating systems: Windows, Linux and macOS (with the limitations described in [Limitations](#9-limitations)).
- On Linux your user must be allowed to open the serial port (usually membership of the `dialout` group).
- The MCP2221A enumerates as a standard USB CDC serial device (USB ID `04D8:00DD`); on most systems no extra driver is required.

---

## 3. Quick start

1. **Build and program the firmware**
   - Open the project in MPLAB X, build it and program the board through the USB Type-C (PKOB) connector.
   - After reset the LCD shows `PC Sys Monitor / Starting...` and then `Waiting for PC..`.
2. **Connect the serial link**
   - Plug a micro-B cable into **J40** and into the PC.
3. **Install the Python dependencies**
   ```bash
   pip install -r requirements.txt
   ```
4. **Run the script**
   ```bash
   python send_system_stats.py --list              # list serial ports
   python send_system_stats.py                     # auto-detect the board
   python send_system_stats.py --port COM5         # Windows
   python send_system_stats.py --port /dev/ttyACM0 # Linux
   python send_system_stats.py --dry-run           # print frames, no board needed
   ```
5. The LCD starts to show the PC data, and the LEDs show the CPU load.

### Command-line options

| Option | Default | Description |
|--------|---------|-------------|
| `-p`, `--port` | auto-detect | Serial port (`COM5`, `/dev/ttyACM0`, …). |
| `-b`, `--baud` | `9600` | Baud rate. Must match `BAUD_RATE` in the firmware. |
| `-i`, `--interval` | `1.0` | Seconds between frames (minimum `0.2`). |
| `--disk-path` | system root | Path whose disk usage is reported. |
| `--iface` | all interfaces | Network interface to measure (e.g. `eth0`, `Wi-Fi`). |
| `-l`, `--list` | – | List serial ports and exit. |
| `--dry-run` | – | Do not open any port; only print the frames. |
| `-v`, `--verbose` | – | Print frames and the answers from the board. |

---

## 4. Serial protocol

Plain ASCII, one line per frame, **9600 baud, 8N1**, no flow control.

```
$PCSTAT,<cpu>,<ram>,<ram_used_mb>,<ram_total_mb>,<disk>,<down_kBps>,<up_kBps>,<temp_c>,<batt>,<plugged>,<uptime_s>,<freq_mhz>,<procs>*HH\r\n
```

| # | Field | Unit / range | Notes |
|---|-------|--------------|-------|
| 0 | `cpu` | % (0–100) | Total CPU load. |
| 1 | `ram` | % (0–100) | RAM usage. |
| 2 | `ram_used_mb` | MB | RAM in use. |
| 3 | `ram_total_mb` | MB | Installed RAM. |
| 4 | `disk` | % (0–100) | Usage of `--disk-path`. |
| 5 | `down_kBps` | kB/s | 1 kB = 1000 bytes. |
| 6 | `up_kBps` | kB/s | Same unit as download. |
| 7 | `temp_c` | °C | `-1` if not available. |
| 8 | `batt` | % | `-1` if the PC has no battery. |
| 9 | `plugged` | 1 / 0 / -1 | 1 = AC power, 0 = battery, -1 = unknown / no battery. |
| 10 | `uptime_s` | seconds | Time since boot. |
| 11 | `freq_mhz` | MHz | `0` if not available. |
| 12 | `procs` | count | Number of running processes. |

- **Checksum `HH`**: XOR of all characters between `$` and `*` (both excluded), written as two hexadecimal digits.
- **Acknowledge**: after every valid frame the board answers `OK\r\n`. At power-up it also sends `PC System Monitor ready`.
- **Field order** is fixed: it must be identical in the `FIELDS` tuple of the Python script and in the `enum` of the firmware.
- **Example** (checksum value illustrative):
  ```
  $PCSTAT,23,58,9420,16046,61,120,15,54,-1,-1,86400,3600,312*5A
  ```

---

## 5. PC side: `send_system_stats.py`

### How it works

1. **Argument parsing** (`parse_args`): validates options; the interval has a minimum of 0.2 s.
2. **`StatsCollector`**: keeps the state needed to compute rates.
   - CPU load: `psutil.cpu_percent(interval=None)`. It is *primed* in the constructor because the first call always returns 0.
   - Network speed: difference between two reads of the byte counters divided by the elapsed time (`time.monotonic()`), for all interfaces together or for the one selected with `--iface`.
   - RAM, disk, uptime, process count and CPU frequency are read directly from `psutil`.
3. **`read_cpu_temperature()`**: iterates over the sensors returned by `psutil.sensors_temperatures()`, trying known names first (`coretemp`, `k10temp`, `zenpower`, `cpu_thermal`, `acpitz`…) and preferring *package/Tctl/Tdie/CPU* labels; otherwise it uses the hottest core. Returns `None` when unavailable.
4. **`read_battery()`**: returns `(percent, plugged)` or `(-1, -1)` without battery.
5. **`build_frame()`**: builds the `$PCSTAT,…*HH\r\n` frame and computes the XOR checksum.
6. **Serial handling**
   - `find_port()` auto-detects the board by USB VID/PID (`04D8:00DD`, MCP2221A).
   - `open_port()` opens the port as 8N1 with `timeout=0` (non-blocking reads) and `write_timeout=2`.
   - `print_ports()` implements `--list` and marks the Explorer 16/32 port.
7. **Main loop** (`main`):
   - Automatic **(re)connection** every 2 s if the board is not found or the cable is unplugged.
   - Scheduling with an absolute `next_tick`, so the period does not drift. If the script falls behind it does not try to catch up.
   - After each write it reads (non-blocking) any answer and counts `OK` acknowledgements.
   - Clean shutdown on `Ctrl+C`.

### Notes

- `--dry-run` allows testing without hardware.
- Values are sent as integers; non-available values use the sentinels `-1` (temperature, battery, plugged) or `0` (frequency).

---

## 6. Firmware: `pc_system_monitor_lcd.c`

### Clock and configuration

- Internal **FRC oscillator, 8 MHz, no PLL** → **FCY = 4 MHz**.
- Configuration bits: `FNOSC = FRC`, `POSCMD = NONE`, `IOL1WAY = OFF` (allows PPS configuration), `FWDTEN = OFF`, `JTAGEN = OFF` (frees RA0–RA5 for the LEDs).

### Pin usage

| Function | Pin | PIM pin / notes |
|----------|-----|-----------------|
| UART2 RX | RF4 / RP10 | PIM pin 49 (`P49_RXB`), from MCP2221A TX |
| UART2 TX | RF5 / RP17 | PIM pin 50 (`P50_TXB`), to MCP2221A RX |
| LCD D0–D7 | RE0–RE7 | PIM pins 93, 94, 98, 99, 100, 3, 4, 5 |
| LCD RS | RB15 | PIM pin 44 (analog function disabled) |
| LCD E | RD4 | PIM pin 81 |
| LCD R/W | RD5 | PIM pin 82, held low (write-only) |
| LEDs D3–D10 | RA0–RA7 | CPU load bar |
| Button S3 | RD6 | Next page |
| Button S4 | RD13 | Previous page |
| Button S6 | RD7 | Auto-rotation on/off |

> **Important:** verify the UART pins against the *PIC24FJ1024GB610 PIM Information Sheet* of your PIM revision. If the MCP2221A is routed to other remappable pins, change the PPS lines in `uart_init()`.

### Modules

| Module | Functions | Description |
|--------|-----------|-------------|
| **Millisecond tick** | `timer1_init`, `_T1Interrupt`, `millis` | Timer1 with 1:8 prescaler and `PR1 = 499` generates a 1 ms interrupt (500 kHz / 500). `millis()` reads the 32-bit counter twice until both reads match. |
| **UART2** | `uart_init`, `_U2RXInterrupt`, `uart_putc`, `uart_puts` | PPS mapping, 9600 baud with `BRGH = 1` (`U2BRG = 103`). Reception is interrupt-driven into a **256-byte ring buffer**; bytes are dropped if it is full and overrun errors are cleared. Transmission is blocking. |
| **LCD driver** | `lcd_write`, `lcd_cmd`, `lcd_data`, `lcd_init`, `lcd_print_line` | HD44780 in **8-bit mode with bit-banged GPIO**. R/W is held low, so the busy flag is never read; fixed delays are used instead (50 µs per instruction, 2 ms for clear/home). `lcd_print_line` pads or truncates to 16 characters. |
| **Board I/O** | `board_io_init`, `update_leds` | Configures LEDs and buttons (with internal pull-ups). The LED bar shows `round(cpu × 8 / 100)` LEDs. While the link is down, the two outer LEDs blink. |
| **Frame parser** | `feed_byte`, `parse_frame` | `feed_byte` assembles lines starting at `$` and ending at `\r` or `\n` (maximum 120 characters; longer lines are discarded). `parse_frame` checks the header, verifies the XOR checksum, parses the 13 numeric fields with `strtol` and **only then** copies them to `g_stats`. On success the board sends `OK\r\n`. |
| **Pages** | `render_page`, `fmt_rate` | Builds the two 16-character lines of each page. Network rates switch from kB/s to MB/s above 10 000 kB/s. |
| **Buttons** | `buttons_poll` | Polled every 20 ms, active low, falling-edge detection (acts as a simple debounce). |
| **Main loop** | `main` | 1) Process received bytes. 2) Link supervision (5 s timeout). 3) Buttons and page rotation. 4) LEDs. 5) LCD refresh (on demand or at least every 250 ms). |

### User settings (top of the file)

| Macro | Default | Meaning |
|-------|---------|---------|
| `BAUD_RATE` | `9600` | UART speed (must match the PC script). |
| `LINK_TIMEOUT_MS` | `5000` | Time without valid frames before “link lost”. |
| `PAGE_PERIOD_MS` | `3000` | Time each page remains on screen in auto mode. |
| `LCD_REFRESH_MS` | `250` | Maximum time between LCD refreshes. |
| `NUM_PAGES` | `5` | Number of pages (must match `render_page`). |

---

## 7. User interface (LCD, LEDs, buttons)

### LCD pages

| Page | Line 1 | Line 2 |
|------|--------|--------|
| 0 | `CPU 23% RAM 58%` | `DSK 61% BAT 87%` (`BAT ---` without battery) |
| 1 | `Down:   120 kB/s` | `Up:      15 kB/s` (switches to MB/s) |
| 2 | `CPU Temp: 54°C` (`N/A` if unavailable) | `Freq: 3600 MHz` (`N/A` if unavailable) |
| 3 | `Up 1d 03h 25m` | `Bat 87% AC power` / `No battery` |
| 4 | `RAM 9420/16046MB` | `Processes:  312` |

### Status screens

| Situation | LCD | LEDs |
|-----------|-----|------|
| No frame received yet | `PC Sys Monitor` / `Waiting for PC..` | Outer two LEDs blink |
| Link lost (no frame for 5 s) | `No data from PC` / `Check USB/script` | Outer two LEDs blink |
| Link OK | Data pages | CPU load bar (8 LEDs) |

### Buttons

| Button | Action |
|--------|--------|
| **S3** | Next page |
| **S4** | Previous page |
| **S6** | Enable / disable automatic page rotation |

---

## 8. Troubleshooting

| Symptom | Possible cause / solution |
|---------|---------------------------|
| LCD stays on `Waiting for PC..` | Cable not on **J40**; jumpers J37/J38 missing; wrong COM port; baud rate mismatch. Run the script with `-v` and check that `Board ACKs` increases. |
| Script prints “Board not found” | The MCP2221A is not detected. Use `--list` and pass the port with `--port`. |
| “Cannot open COMx” | Port in use by another program (terminal, IDE), or insufficient permissions on Linux (`dialout` group). |
| Link works but LCD text is garbled | Check LCD wiring / PIM pin mapping and the data bus pins (RE0–RE7). |
| `CPU Temp: N/A` | `psutil` provides temperatures only on Linux and FreeBSD. See [Limitations](#9-limitations). |
| `BAT ---` | The PC has no battery (desktop PC, virtual machine). |
| Garbage or no data after changing baud rate | Change `--baud` **and** `BAUD_RATE`, and recheck the BRG error (see below). |
| LEDs RA0–RA5 do not work | `JTAGEN` must be `OFF` in the configuration bits. |

---

## 9. Limitations

**Display and hardware**
- Only a 16x2 text LCD: every page is limited to 32 characters, and only the standard ASCII set plus the degree sign (`0xDF`, HD44780 ROM A00) is used.
- The LCD is write-only (R/W tied low), so timing relies on fixed delays.
- Pin mapping is specific to the Explorer 16/32 + PIC24FJ1024GB610 PIM; other PIMs/boards require changes (PPS, LCD, LEDs, buttons).

**Communication**
- **9600 baud** is a conservative value. With FCY = 4 MHz, faster rates have a large BRG error (e.g. 115 200 baud gives ≈ 8 % error), so the clock must be raised first.
- Unidirectional data flow with a minimal acknowledge: the PC does not use the `OK` to decide anything (no retransmission, no link-quality indicator).
- 8-bit XOR checksum: detects most corruption but is weak, and the protocol has no version field or message types.
- Fixed number and order of fields; adding a field requires changing both sides at the same time.

**PC metrics**
- **CPU temperature is only available on Linux and FreeBSD** through `psutil`; on Windows and macOS the LCD shows `N/A`.
- CPU frequency may be unavailable or inaccurate in virtual machines and on some platforms.
- Only the load of the whole CPU, a single disk path and the total (or one-interface) network traffic are reported. No GPU, per-core, per-disk or disk I/O data.
- Network speed is in kB/s with 1 kB = 1000 bytes, as the firmware expects.

**Software architecture**
- The script must be started manually and keeps running in a terminal; there is no service/auto-start support.
- No configuration file, logging to file, or automated tests.
- Firmware uses `snprintf`/`strtol` from the standard library, which increases code size (not a problem on 1 MB of flash, but relevant if ported to smaller devices).
- No watchdog (`FWDTEN = OFF`): a firmware lock-up would require a manual reset.
- A single page layout is hard-coded in `render_page()`.

---

## 10. Known issues found during code review

Minor problems detected while documenting the code. None of them prevents normal operation, but they are worth fixing.

**Python script**
1. If the interface chosen with `--iface` disappears while running (e.g. a USB network adapter is removed), `_net_counters()` raises `ValueError` inside the main loop, which is not caught, and the script terminates with a traceback.
2. If `psutil.disk_usage()` fails, the script silently reports **0 %**, which is indistinguishable from a real value. A sentinel such as `-1` would be clearer.
3. The `OK` acknowledgement is read right after writing with a non-blocking read, so it usually belongs to the *previous* frame; the `Board ACKs` counter can lag by one and is only informative.
4. The status line is rewritten with `\r` only; if a new line is shorter than the previous one, remaining characters stay on screen.
5. `psutil.cpu_percent(interval=None)` measures since the previous call; if the loop is delayed, the value is averaged over a longer period (acceptable, but worth knowing).

**Firmware**
1. `millis()` reads the 32-bit counter twice and compares, which is not a strict guarantee of atomicity on a 16-bit CPU; a short critical section (disabling the Timer1 interrupt) would be the rigorous solution.
2. The RX interrupt only clears `OERR`; framing and parity errors are not handled or counted.
3. When the RX ring buffer is full, bytes are dropped silently, with no statistics. `g_frames_bad` is counted but never shown or sent.
4. `uart_putc()` and the LCD routines are blocking (busy-wait / `__delay_us`). With the current load this is fine, but long LCD updates delay the processing of incoming bytes (the 256-byte buffer absorbs it).
5. Pressing **S6** toggles auto-rotation without any visual feedback.
6. After a link loss the old values stay in `g_stats` (not displayed, but not cleared).
7. `return 0;` after the infinite loop in `main()` is unreachable (harmless).

---

## 11. Proposed improvements for the next version

### Priority 1: robustness and bug fixes
- [ ] Catch `ValueError` in the collector (missing interface) and fall back to “all interfaces” or report 0 with a warning.
- [ ] Use `-1` as “not available” for disk usage errors and show `N/A` on the LCD.
- [ ] Protect `millis()` with a critical section.
- [ ] Count and handle UART framing/parity errors; expose `g_frames_bad` (e.g. a diagnostics page).
- [ ] Enable the **watchdog timer** in the firmware.
- [ ] Clear the status line correctly (`\r` + padding or ANSI erase).

### Priority 2: protocol
- [ ] Add a **protocol version** field and message types (data, command, ping).
- [ ] Use a stronger integrity check (CRC-8 or CRC-16).
- [ ] Make fields **key/value or TLV based** so that new metrics can be added without breaking older firmware.
- [ ] Make the acknowledge meaningful: use `ACK`/`NAK`, let the PC warn after N missed acknowledgements and add a heartbeat.
- [ ] Bidirectional commands: change page, set refresh rate, backlight, request board status/firmware version from the PC.

### Priority 3: performance and hardware
- [ ] Run the PIC at a higher clock (FRC + PLL, up to 32 MHz FCY) and raise the baud rate to **115 200**; calculate and document the BRG error for each speed.
- [ ] Move to **UART TX/RX interrupts with a TX ring buffer** to remove blocking transmission.
- [ ] Read the LCD busy flag (connect R/W) instead of fixed delays, or use 4-bit mode to free pins.
- [ ] Use a timer or DMA-assisted approach for LED/LCD refresh to decouple it from the main loop.

### Priority 4: features
- [ ] **Cross-platform CPU temperature**: use *LibreHardwareMonitor* / WMI on Windows and `powermetrics` (or a helper tool) on macOS.
- [ ] **GPU** load, temperature and VRAM (e.g. `pynvml` for NVIDIA, `pyadl` or sysfs for AMD).
- [ ] Per-core CPU load, multiple disks, disk I/O (read/write MB/s), swap usage, top process.
- [ ] **Custom LCD characters** (CGRAM) to draw bar graphs and icons (battery, arrow up/down, network).
- [ ] Show the **IP address, hostname or date/time** of the PC.
- [ ] **Alarms**: blink LEDs / show a warning when CPU temperature, RAM or disk exceed configurable thresholds.
- [ ] Persist user settings (selected page, auto-rotation) in flash or EEPROM emulation.
- [ ] User-configurable page list and order (from the PC or by editing a table in the firmware).
- [ ] Visual feedback for button actions (e.g. brief `Auto: ON/OFF` message).

### Priority 5: software engineering
- [ ] Run as a **background service** (systemd unit, Windows Task Scheduler / service, macOS launchd) and document the setup.
- [ ] Configuration file (YAML/TOML/INI) in addition to command-line options.
- [ ] Logging (`logging` module) with levels instead of `print`.
- [ ] Unit tests: frame building and checksum on the PC side; a host-compiled test of `parse_frame()` for the firmware, using shared test vectors.
- [ ] Package the script (`pyproject.toml`, console entry point) and pin tested dependency versions.
- [ ] Provide a pre-built `.hex` file, an MPLAB X project (`.X`) and photos/diagram of the hardware setup in the repository.
- [ ] Add CI (GitHub Actions) for linting (`ruff`/`flake8`) and Python tests.
- [ ] Add a `LICENSE` file.

---

## 12. License

No license has been defined yet. Add a `LICENSE` file (for example MIT or GPL-3.0) before publishing or accepting contributions.
