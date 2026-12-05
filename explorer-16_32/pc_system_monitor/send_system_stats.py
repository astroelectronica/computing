#!/usr/bin/env python3

"""
send_system_stats.py
====================
Reads the real-time status of this PC with `psutil` and sends it once per
second over a USB serial port to an Explorer 16/32 development board running
the "pc_system_monitor_lcd" firmware (PIC24FJ1024GB610 PIM).

    PC (Python + psutil)  --USB-->  MCP2221A (J40)  -->  UART2  -->  PIC24FJ1024GB610

Frame format (ASCII, one line per second, 9600 baud, 8N1):

    $PCSTAT,<cpu>,<ram>,<ram_used_mb>,<ram_total_mb>,<disk>,<down_kBps>,
            <up_kBps>,<temp_c>,<batt>,<plugged>,<uptime_s>,<freq_mhz>,<procs>*HH\\r\\n

    cpu            CPU load, percent (0-100)
    ram            RAM usage, percent (0-100)
    ram_used_mb    RAM in use, MB
    ram_total_mb   installed RAM, MB
    disk           disk usage of --disk-path, percent (0-100)
    down_kBps      network download speed, kB/s (1 kB = 1000 bytes)
    up_kBps        network upload speed, kB/s
    temp_c         CPU temperature in degrees C, -1 if not available
    batt           battery charge, percent, -1 if there is no battery
    plugged        1 = on AC power, 0 = on battery, -1 = unknown / no battery
    uptime_s       seconds since the PC booted
    freq_mhz       current CPU frequency in MHz, 0 if not available
    procs          number of running processes
    HH             checksum: XOR of all characters between '$' and '*', in hex

The board answers "OK" after every valid frame (shown with --verbose).

Usage examples:
    python send_system_stats.py --list              # list serial ports
    python send_system_stats.py                     # auto-detect the board
    python send_system_stats.py --port COM5         # Windows
    python send_system_stats.py --port /dev/ttyACM0 # Linux
    python send_system_stats.py --dry-run           # print frames, no board needed
"""

import argparse
import os
import sys
import time

try:
    import psutil
except ImportError:
    sys.exit("The 'psutil' package is missing. Install it with: pip install -r requirements.txt")

try:
    import serial
    from serial.tools import list_ports
except ImportError:
    sys.exit("The 'pyserial' package is missing. Install it with: pip install -r requirements.txt")


# USB IDs of the MCP2221A USB-to-UART bridge on the Explorer 16/32 board
MCP2221A_VID = 0x04D8
MCP2221A_PID = 0x00DD

DEFAULT_BAUD = 9600          # must match BAUD_RATE in the firmware
DEFAULT_INTERVAL = 1.0       # seconds between frames
RECONNECT_DELAY = 2.0        # seconds between reconnection attempts

# Order of the fields in the frame (must match the firmware)
FIELDS = (
    "cpu", "ram", "ram_used_mb", "ram_total_mb", "disk",
    "down_kbps", "up_kbps", "temp_c", "batt", "plugged",
    "uptime_s", "freq_mhz", "procs",
)

# Temperature sensor names to try first (Linux / FreeBSD)
PREFERRED_SENSORS = ("coretemp", "k10temp", "zenpower", "cpu_thermal",
                     "cpu-thermal", "acpitz", "soc_thermal")


# ---------------------------------------------------------------------------
# Reading the system values
# ---------------------------------------------------------------------------

def read_cpu_temperature():
    """Returns the CPU temperature in degrees C (int) or None if unavailable.

    psutil only provides temperatures on Linux and FreeBSD; on Windows and
    macOS this function returns None and the board shows "N/A".
    """
    if not hasattr(psutil, "sensors_temperatures"):
        return None
    try:
        sensors = psutil.sensors_temperatures()
    except Exception:
        return None
    if not sensors:
        return None

    def pick(entries):
        # Prefer the package / die sensor, otherwise the hottest core
        for entry in entries:
            label = (entry.label or "").lower()
            if label.startswith(("package", "tctl", "tdie", "cpu")):
                return entry.current
        return max(entry.current for entry in entries)

    for name in PREFERRED_SENSORS:
        if sensors.get(name):
            return int(round(pick(sensors[name])))
    for entries in sensors.values():
        if entries:
            return int(round(pick(entries)))
    return None


def read_battery():
    """Returns (percent, plugged); (-1, -1) if there is no battery."""
    if not hasattr(psutil, "sensors_battery"):
        return -1, -1
    try:
        battery = psutil.sensors_battery()
    except Exception:
        return -1, -1
    if battery is None:
        return -1, -1
    plugged = -1 if battery.power_plugged is None else int(bool(battery.power_plugged))
    return int(round(battery.percent)), plugged


class StatsCollector:
    """Collects the system values; keeps the state needed for rates (network, CPU)."""

    def __init__(self, disk_path, iface=None):
        self.disk_path = disk_path
        self.iface = iface
        psutil.cpu_percent(interval=None)   # first call always returns 0.0: prime it
        self._last_recv, self._last_sent = self._net_counters()
        self._last_time = time.monotonic()

    def _net_counters(self):
        if self.iface:
            counters = psutil.net_io_counters(pernic=True)
            if self.iface not in counters:
                names = ", ".join(sorted(counters))
                raise ValueError(f"Network interface '{self.iface}' not found. Available: {names}")
            c = counters[self.iface]
        else:
            c = psutil.net_io_counters()
        return c.bytes_recv, c.bytes_sent

    def collect(self):
        now = time.monotonic()
        recv, sent = self._net_counters()
        dt = max(now - self._last_time, 1e-3)
        down = max(0, recv - self._last_recv) / dt / 1000.0
        up = max(0, sent - self._last_sent) / dt / 1000.0
        self._last_recv, self._last_sent, self._last_time = recv, sent, now

        mem = psutil.virtual_memory()
        try:
            disk = psutil.disk_usage(self.disk_path).percent
        except OSError:
            disk = 0
        temp = read_cpu_temperature()
        batt, plugged = read_battery()
        try:
            freq = psutil.cpu_freq()
            freq_mhz = int(round(freq.current)) if freq else 0
        except Exception:
            freq_mhz = 0

        return {
            "cpu": int(round(psutil.cpu_percent(interval=None))),
            "ram": int(round(mem.percent)),
            "ram_used_mb": int(mem.used // (1024 * 1024)),
            "ram_total_mb": int(mem.total // (1024 * 1024)),
            "disk": int(round(disk)),
            "down_kbps": int(round(down)),
            "up_kbps": int(round(up)),
            "temp_c": -1 if temp is None else temp,
            "batt": batt,
            "plugged": plugged,
            "uptime_s": int(time.time() - psutil.boot_time()),
            "freq_mhz": freq_mhz,
            "procs": len(psutil.pids()),
        }


def build_frame(stats):
    """Builds the ASCII frame: $PCSTAT,v1,...,vN*HH\\r\\n"""
    payload = "PCSTAT," + ",".join(str(int(stats[name])) for name in FIELDS)
    checksum = 0
    for byte in payload.encode("ascii"):
        checksum ^= byte
    return f"${payload}*{checksum:02X}\r\n".encode("ascii")


# ---------------------------------------------------------------------------
# Serial port handling
# ---------------------------------------------------------------------------

def print_ports():
    ports = list(list_ports.comports())
    if not ports:
        print("No serial ports found.")
        return
    for p in sorted(ports, key=lambda item: item.device):
        vid_pid = f"{p.vid:04X}:{p.pid:04X}" if p.vid is not None else "----:----"
        mark = "   <-- Explorer 16/32 (MCP2221A)" if (p.vid, p.pid) == (MCP2221A_VID, MCP2221A_PID) else ""
        print(f"  {p.device:<14} {vid_pid}  {p.description}{mark}")


def find_port():
    """Returns the serial port of the board's MCP2221A, or None."""
    ports = list(list_ports.comports())
    for p in ports:
        if (p.vid, p.pid) == (MCP2221A_VID, MCP2221A_PID):
            return p.device
    return None


def open_port(port, baud):
    return serial.Serial(port, baudrate=baud, bytesize=serial.EIGHTBITS,
                         parity=serial.PARITY_NONE, stopbits=serial.STOPBITS_ONE,
                         timeout=0, write_timeout=2)


# ---------------------------------------------------------------------------
# Main program
# ---------------------------------------------------------------------------

def parse_args():
    parser = argparse.ArgumentParser(
        description="Send PC system statistics over USB serial to the Explorer 16/32 board.")
    parser.add_argument("-p", "--port",
                        help="serial port (COM5, /dev/ttyACM0, ...). Default: auto-detect the MCP2221A")
    parser.add_argument("-b", "--baud", type=int, default=DEFAULT_BAUD,
                        help=f"baud rate (default {DEFAULT_BAUD}; must match the firmware)")
    parser.add_argument("-i", "--interval", type=float, default=DEFAULT_INTERVAL,
                        help="seconds between frames (default 1.0)")
    parser.add_argument("--disk-path", default=os.path.abspath(os.sep),
                        help="path whose disk usage is reported (default: the root / system drive)")
    parser.add_argument("--iface",
                        help="network interface to measure (default: all interfaces together)")
    parser.add_argument("-l", "--list", action="store_true", help="list the serial ports and exit")
    parser.add_argument("--dry-run", action="store_true",
                        help="do not open any serial port; just print the frames")
    parser.add_argument("-v", "--verbose", action="store_true",
                        help="print the frames and the answers received from the board")
    args = parser.parse_args()
    if args.interval < 0.2:
        parser.error("--interval must be at least 0.2 seconds")
    return args


def main():
    args = parse_args()

    if args.list:
        print_ports()
        return 0

    try:
        collector = StatsCollector(args.disk_path, args.iface)
    except ValueError as error:
        print(error, file=sys.stderr)
        return 1

    ser = None
    acks = 0
    print("Sending system stats every %.1f s. Press Ctrl+C to stop." % args.interval)
    next_tick = time.monotonic()

    try:
        while True:
            # --- (re)connect to the board ---
            if ser is None and not args.dry_run:
                port = args.port or find_port()
                if port is None:
                    print("\rBoard not found. Connect the micro-B cable to J40 (use --list to see the ports)... ",
                          end="", flush=True)
                    time.sleep(RECONNECT_DELAY)
                    next_tick = time.monotonic()
                    continue
                try:
                    ser = open_port(port, args.baud)
                    print(f"\nConnected to {port} at {args.baud} baud.")
                except (serial.SerialException, OSError) as error:
                    print(f"\rCannot open {port}: {error}", end="", flush=True)
                    time.sleep(RECONNECT_DELAY)
                    next_tick = time.monotonic()
                    continue

            # --- read the values and send them ---
            stats = collector.collect()
            frame = build_frame(stats)

            if args.dry_run:
                print(frame.decode("ascii").rstrip())
            else:
                try:
                    ser.write(frame)
                    ser.flush()
                    answer = ser.read(256)   # non-blocking (timeout=0)
                    acks += answer.count(b"OK")
                except (serial.SerialException, OSError) as error:
                    print(f"\nSerial connection lost ({error}). Reconnecting...")
                    try:
                        ser.close()
                    except Exception:
                        pass
                    ser = None
                    continue

                temp = "N/A" if stats["temp_c"] < 0 else f"{stats['temp_c']}C"
                line = (f"CPU {stats['cpu']:3d}%  RAM {stats['ram']:3d}%  DISK {stats['disk']:3d}%  "
                        f"Down {stats['down_kbps']:6d} kB/s  Up {stats['up_kbps']:6d} kB/s  "
                        f"Temp {temp:>4}  Board ACKs: {acks}")
                if args.verbose:
                    print(line)
                    print("  " + frame.decode("ascii").rstrip())
                else:
                    print("\r" + line, end="", flush=True)

            # --- wait until the next tick (keeps exactly 1 frame per interval) ---
            next_tick += args.interval
            delay = next_tick - time.monotonic()
            if delay > 0:
                time.sleep(delay)
            else:
                next_tick = time.monotonic()   # we fell behind: do not try to catch up

    except KeyboardInterrupt:
        print("\nStopped.")
    finally:
        if ser is not None:
            ser.close()
    return 0


if __name__ == "__main__":
    sys.exit(main())
