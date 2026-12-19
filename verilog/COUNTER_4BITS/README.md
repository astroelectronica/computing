# OpenCircuitX Verilog Example: 4-Bit Up Counter

## Overview

This is a complete OpenCircuitX example that demonstrates:

- writing a Verilog design module with **sequential logic** (clocked state);
- using a **multi-bit bus** as the counter output;
- using an **asynchronous reset** and a **synchronous enable**;
- writing a Verilog testbench with a generated clock;
- generating a VCD waveform file;
- running the simulation from OpenCircuitX with **F6**;
- inspecting the result in the **Waveform** tab.

The design is a **4-bit up counter**:

```text
On rst = 1:        q <= 4'b0000   (asynchronous)
On posedge clk:
    if en = 1:     q <= q + 1     (modulo 16)
    if en = 0:     q <= q         (hold)
```

- `clk` is the clock input.
- `rst` is the asynchronous reset (active high).
- `en` is the enable (active high, synchronous).
- `q[3:0]` is the 4-bit counter value.

The counter counts from `0000` (0) to `1111` (15) and then wraps around
to `0000` on the next enabled clock edge.

---

## Requirements

### OpenCircuitX

- OpenCircuitX 1.1.0 or later is recommended.
- The example was written for the Icarus Verilog simulation path.

### Simulation tools

OpenCircuitX needs these two executables:

| Tool | Executable | Purpose |
|---|---|---|
| Icarus Verilog | `iverilog.exe` | Compiles the Verilog files |
| Icarus runtime | `vvp.exe` | Runs the compiled simulation |

The easiest way to obtain both is to install **OSS CAD Suite**, which
bundles Icarus Verilog, Yosys, nextpnr and other tools in one download.

After installing OSS CAD Suite, configure the paths in OpenCircuitX:

1. Open **Tools > Settings**.
2. Locate the Icarus Verilog / simulation settings.
3. Point the compiler to `...\oss-cad-suite\bin\iverilog.exe`.
4. Point the runtime to `...\oss-cad-suite\bin\vvp.exe`.
5. Save the settings.

If `iverilog` and `vvp` are already on your Windows `PATH`, OpenCircuitX
should find them automatically.

---

## Project structure

```text
COUNTER_4BITS\
├── counter_4bits.v          Design module
├── tb_counter_4bits.v       Testbench
├── counter_4bits.ocxproj    OpenCircuitX project file
└── README.md                This file
```

The `.ocxproj` file tells OpenCircuitX:

- which language is used;
- which files belong to the project;
- which file is the simulation top level;
- how long the simulation should run.

**Open the project through `counter_4bits.ocxproj`.** Do not open the `.v`
files on their own, because the project file defines the relationship
between the design and the testbench.

---

## Architecture of each file

### `counter_4bits.v`

This is the design under test.

```verilog
module counter_4bits (
    input  wire       clk,
    input  wire       rst,
    input  wire       en,
    output reg  [3:0] q
);
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            q <= 4'b0000;
        end else if (en) begin
            q <= q + 4'd1;
        end
    end
endmodule
```

- `clk` is a scalar input.
- `rst` is a scalar input (asynchronous reset, active high).
- `en` is a scalar input (synchronous enable, active high).
- `q` is a 4-bit output bus, declared as `reg` because it is assigned
  inside an `always` block.

The `always` block is sensitive to `posedge clk` **and** `posedge rst`:

- When `rst` rises, `q` is cleared immediately, without waiting for the
  clock. This is an **asynchronous reset**.
- On a rising edge of `clk`, if `rst` is low and `en` is high, `q`
  increments by 1.
- If `en` is low, `q` is not assigned, so it **holds** its previous value
  (this is the behavior of a register with a clock enable).

The non-blocking assignment `<=` is used inside the `always` block, which
is the correct style for sequential logic.

The counter is naturally modulo-16: when `q` reaches `4'b1111` (15),
the next increment wraps it to `4'b0000` (0), because the addition is
performed on a 4-bit vector.

### `tb_counter_4bits.v`

This is the testbench. It has no ports and is not intended to be
synthesized. Its purpose is to generate stimulus and record waveforms.

It contains:

1. **Clock generator**:
   ```verilog
   always #5 clk = ~clk;
   ```
   This produces a square wave with a period of 10 ns (100 MHz).
   The clock runs for the entire simulation.

2. **Initial values**: `clk = 0`, `rst = 1`, `en = 0`.

3. **Waveform dump**:
   ```verilog
   $dumpfile("tb_counter_4bits.vcd");
   $dumpvars(0, tb_counter_4bits);
   ```
   Required for the OpenCircuitX Waveform tab.

4. **Stimulus sequence**:
   - Hold reset for 12 ns (two clock edges), then release it.
   - Enable the counter and let it run for 200 ns (20 clock cycles).
   - Disable the counter for 40 ns to observe the hold behavior.
   - Pulse reset again for 10 ns to observe the asynchronous clear.
   - Re-enable and run for 50 ns more.
   - `$finish` after 320 ns of total simulation time.

The testbench declares:

- `reg clk, rst, en;` for the three inputs.
- `wire [3:0] q;` for the 4-bit output bus.

The testbench instantiates the design as `DUT`:

```verilog
counter_4bits DUT (
    .clk(clk),
    .rst(rst),
    .en(en),
    .q(q)
);
```

The simulation ends at `$finish`, which occurs at approximately 320 ns.
The project file sets `RunTime=400ns` to leave some margin beyond the
end of the stimulus.

### `counter_4bits.ocxproj`

This is an INI-style OpenCircuitX project file. The important fields are:

```ini
[Language]
Primary=Verilog
VerilogStandard=2001

[Files]
Count=2
File0=counter_4bits.v
File1=tb_counter_4bits.v

[Simulation]
TopEntity=tb_counter_4bits
RunTime=400ns
TimeResolution=1ns
```

Key points:

- `Primary=Verilog` selects the Verilog toolchain.
- `File0` is the design file.
- `File1` is the testbench.
- `TopEntity=tb_counter_4bits` tells OpenCircuitX to simulate the
  testbench, not the design module directly.
- `RunTime=400ns` is the maximum simulation time. The testbench calls
  `$finish` at about 320 ns, so the effective end is driven by `$finish`.

### `README.md`

This file explains the example, the files, the expected result and the
execution procedure.

---

## How the 4-bit counter works

The counter increments on each rising edge of `clk` when `en = 1`. The
sequence of values is:

```text
0000 → 0001 → 0010 → ... → 1111 → 0000 → 0001 → ...
  0      1      2          15      0      1
```

The `rst` signal overrides everything: when it is high, `q` is cleared
to `0000` **immediately**, regardless of the clock or `en`.

The `en` signal controls whether the counter advances or holds:

- `en = 1`: on the next rising clock edge, `q` increments.
- `en = 0`: `q` stays at its current value.

This is the classic **enable** behavior of a synchronous counter: the
clock keeps running, but the counter only updates when enabled.

### Asynchronous vs. synchronous reset

This example uses an **asynchronous reset**: the `always` block is
sensitive to `posedge rst`, so `q` is cleared the moment `rst` rises,
even if no clock edge occurs.

The alternative is a **synchronous reset**, in which `q` is cleared only
on the next rising clock edge. The code would be:

```verilog
always @(posedge clk) begin
    if (rst) q <= 4'b0000;
    else if (en) q <= q + 1;
end
```

The asynchronous version is used here because it is the same style as
the 2-bit counter example from the previous project, and because it
makes the reset visible immediately in the waveform.

### Why a 4-bit counter?

A 4-bit counter is the smallest counter that shows a full wrap-around
within a reasonable simulation time. With a 10 ns clock period, the
counter reaches 15 in 15 cycles (150 ns), and wraps to 0 on the 16th
enabled clock edge. This makes the complete `0 → 15 → 0` cycle visible
in the waveform without needing a long simulation.

A 4-bit counter is also the basic building block for:

- **Frequency dividers**: each bit of `q` toggles at half the frequency
  of the previous bit, so `q[0]` is `clk/2`, `q[1]` is `clk/4`,
  `q[2]` is `clk/8`, `q[3]` is `clk/16`.
- **Timers and event counters**.
- **Address generators** for small memories.
- **State machines** with a sequential state index.

---

## How to run the example in OpenCircuitX

1. Start OpenCircuitX.
2. Select **Open Project**.
3. Navigate to:
   ```text
   C:\verilog\COUNTER_4BITS\counter_4bits.ocxproj
   ```
4. Open the project.
5. Open `tb_counter_4bits.v` in the HDL Editor if it is not already
   active.
6. Press **F6** to run the simulation.

OpenCircuitX will:

- pass the project Verilog files to Icarus Verilog;
- compile the design and testbench;
- run the simulation with `vvp`;
- load the generated VCD waveform data;
- switch to the **Waveform** tab.

---

## Expected result

The simulation runs from 0 ns to approximately 320 ns.

### Initial reset (0–12 ns)

| Time interval | `rst` | `en` | `clk` | `q` |
|---|---:|---:|---:|---:|
| 0 ns – 12 ns | 1 | 0 | toggling | **0000** |

`rst` is high, so `q` is held at `0000` asynchronously.

### Counter enabled (14–214 ns)

`rst` is released at 12 ns. `en` is asserted at 14 ns. On the next
rising clock edge (at 15 ns), `q` becomes `0001`. It then increments
on every subsequent rising clock edge:

| Time interval | `q` (binary) | `q` (decimal) |
|---|---:|---:|
| 14 ns – 15 ns | 0000 | 0 |
| 15 ns – 25 ns | 0001 | 1 |
| 25 ns – 35 ns | 0010 | 2 |
| 35 ns – 45 ns | 0011 | 3 |
| 45 ns – 55 ns | 0100 | 4 |
| 55 ns – 65 ns | 0101 | 5 |
| 65 ns – 75 ns | 0110 | 6 |
| 75 ns – 85 ns | 0111 | 7 |
| 85 ns – 95 ns | 1000 | 8 |
| 95 ns – 105 ns | 1001 | 9 |
| 105 ns – 115 ns | 1010 | 10 |
| 115 ns – 125 ns | 1011 | 11 |
| 125 ns – 135 ns | 1100 | 12 |
| 135 ns – 145 ns | 1101 | 13 |
| 145 ns – 155 ns | 1110 | 14 |
| 155 ns – 165 ns | 1111 | 15 |
| 165 ns – 175 ns | **0000** | **0** (wrap) |
| 175 ns – 185 ns | 0001 | 1 |
| 185 ns – 195 ns | 0010 | 2 |
| 195 ns – 205 ns | 0011 | 3 |
| 205 ns – 214 ns | 0100 | 4 |

The key point is the **wrap-around** at 165 ns: when `q` reaches `1111`
(15), the next enabled clock edge brings it back to `0000` (0). This
confirms that the counter is modulo-16.

### Counter disabled (214–254 ns)

At 214 ns, `en` is set to 0. The counter **holds** its value (`0100`)
until `en` is reasserted. This demonstrates the enable behavior: the
clock keeps running, but `q` does not change.

### Reset pulse (254–264 ns)

At 254 ns, `rst` is pulsed high for 10 ns. `q` is cleared to `0000`
**asynchronously**, i.e., immediately when `rst` rises, without waiting
for a clock edge. This is visible as a sudden transition of `q` to
`0000` at 254 ns.

### Re-enabled (264–314 ns)

After the reset pulse, `en` is reasserted and the counter counts from
`0000` again. The simulation ends at about 320 ns.

---

## Comparison with the previous examples

This is the first example that combines **sequential logic** with a
**multi-bit bus**. The main differences are:

- **Clock and reset**: `clk`, `rst` and `en` are added.
- **Multi-bit output**: `q[3:0]`.
- **Clock generator in the testbench**: `always #5 clk = ~clk;`.
- **Longer simulation**: about 320 ns instead of 200 ns.
- **The testbench includes a hold phase and a second reset pulse** to
  demonstrate the enable and reset behaviors.

| Aspect | ADDER_4BITS | COUNTER_4BITS |
|---|---|---|
| Design file | `adder_4bits.v` | `counter_4bits.v` |
| Logic type | Combinational | **Sequential** |
| Clock | No | **Yes** (`clk`) |
| Reset | No | **Yes** (`rst`, asynchronous) |
| Enable | No | **Yes** (`en`) |
| Output bus | `sum[3:0]` | `q[3:0]` |
| Internal state | None | **4-bit register** |
| Testbench clock | No | **Yes** (`always #5 clk = ~clk;`) |
| Stimulus duration | 200 ns | **≈320 ns** |
| `RunTime` | 250 ns | **400 ns** |

A useful exercise is to compare the counter waveform with the
ADDER_4BITS example:

- The adder is purely combinational: its outputs change immediately
  when the inputs change.
- The counter is sequential: its output `q` changes **only** on rising
  clock edges (or on the asynchronous reset). Between clock edges,
  `q` is stable.

This difference is the essence of sequential logic: **the clock
synchronizes the updates**.

---

## Generated files

After pressing **F6**, Icarus Verilog creates:

```text
tb_counter_4bits.vcd
```

in the project folder.

This file contains the recorded signal changes. OpenCircuitX reads it to
populate the Waveform tab.

The VCD file is generated automatically. It is not part of the original
project and does not need to be committed to version control.

---

## Why the RTL View does not show a schematic

In the current OpenCircuitX versions, the **RTL View** parses **VHDL only**.
It does not generate a schematic from Verilog source, and it does not read
Yosys synthesis output.

Therefore, for this Verilog example:

- the **HDL Editor** works;
- the **Waveform Viewer** works;
- the **RTL View** will not show a gate-level schematic.

This is a documented limitation of OpenCircuitX, not an error in the
example. To inspect a Verilog design graphically, use an external flow such
as Yosys followed by `netlistsvg`, or use a VHDL equivalent for the RTL View.

---

## Troubleshooting

### `F6` does nothing or reports that the simulator is not found

Configure the Icarus Verilog paths:

1. Open **Tools > Settings**.
2. Set `iverilog` to the path of `iverilog.exe`.
3. Set `vvp` to the path of `vvp.exe`.
4. Save and try again.

If you use OSS CAD Suite, both executables are in its `bin` folder.

### The Waveform tab is empty

Check the following:

1. The testbench contains:
   ```verilog
   $dumpfile("tb_counter_4bits.vcd");
   $dumpvars(0, tb_counter_4bits);
   ```
2. The simulation actually ran to completion.
3. The file `tb_counter_4bits.vcd` exists in the project folder.
4. `tb_counter_4bits` is set as the simulation top level in the project
   file.

### The simulation stops immediately

Make sure the project is opened through `counter_4bits.ocxproj`, not by
opening only `counter_4bits.v`. The project file sets
`TopEntity=tb_counter_4bits`, which is required for the testbench to run.

### `q` does not change at all

Check that `en` is high during the counting phase. In the testbench,
`en` is asserted at 14 ns and remains high until 214 ns. If `en` is low
from the start, `q` will stay at `0000`.

### `q` changes on the wrong clock edge

Check that the `always` block uses `posedge clk` (rising edge). If you
wrote `negedge clk`, the counter would increment on the falling edge
instead.

### `q` does not reset immediately when `rst` goes high

Check that the sensitivity list includes `posedge rst`:

```verilog
always @(posedge clk or posedge rst)
```

If you wrote only `always @(posedge clk)`, the reset would be
**synchronous** and would only take effect on the next rising clock
edge.

### `q` resets but never counts

Check that the `else if (en)` branch is present and that `en` is high
during the counting phase. If the `if (rst)` branch is taken because
`rst` is stuck high, `q` will stay at `0000`.

### `q` counts but does not wrap around

Check that `q` is declared as `output reg [3:0] q` (4 bits). If `q` is
wider (for example 5 bits), the counter will count up to 31 and wrap at
32, not at 16.

### The simulation ends earlier than expected

Check the `RunTime` in the project file. It should be at least as long
as the total stimulus duration (about 320 ns). If `RunTime` is smaller,
the simulation will be cut off before the stimulus finishes.

---

## Optional: command-line verification

If Icarus Verilog is available on your `PATH`, you can also verify the
example outside OpenCircuitX:

```bat
cd C:\verilog\COUNTER_4BITS
iverilog -g2012 -o counter_4bits_sim.vvp counter_4bits.v tb_counter_4bits.v
vvp counter_4bits_sim.vvp
```

This should produce `tb_counter_4bits.vcd` in the same folder.

---

## Summary

This example demonstrates the complete Verilog simulation flow in
OpenCircuitX, and it is the first example that combines **sequential
logic** with a **multi-bit bus**:

```text
counter_4bits.v  +  tb_counter_4bits.v
        │
        ▼
   Icarus Verilog
        │
        ▼
   tb_counter_4bits.vcd
        │
        ▼
 OpenCircuitX Waveform tab
```

Expected result: `q` increments by 1 on each rising clock edge when
`en = 1`, wraps from `1111` to `0000`, holds when `en = 0`, and is
cleared immediately when `rst = 1`.