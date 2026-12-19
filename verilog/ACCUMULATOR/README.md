# OpenCircuitX Verilog Example: Parameterizable N-Bit Accumulator

## Overview

This is a complete OpenCircuitX example that demonstrates:

- combining **sequential logic** (register) with **arithmetic** (`+`);
- using a **`parameter`** to make the accumulator width-independent;
- the **reset / enable / accumulate** pattern of a real register-transfer
  block;
- **wrap-around** (truncation) when the accumulated sum exceeds the
  maximum unsigned value of the width;
- writing a Verilog testbench with a generated clock;
- generating a VCD waveform file;
- running the simulation from OpenCircuitX with **F6**;
- inspecting the result in the **Waveform** tab.

The design is a **parameterizable N-bit accumulator**:

```text
On rst = 1 (asynchronous): acc <= 0
On posedge clk:
    if en = 1:             acc <= acc + din
    if en = 0:             acc <= acc       (hold)
```

- `clk` is the clock input.
- `rst` is the asynchronous reset (active high).
- `en` is the synchronous enable (active high).
- `din` is the WIDTH-bit value to be added.
- `acc` is the WIDTH-bit accumulator register.

The accumulator is the basic building block of:

- **Digital integrators** and ramp generators (a constant `din = 1` is a
  counter);
- **MAC units** (multiply-accumulate) in DSPs;
- **IIR filters** (running sums of scaled samples);
- **Direct digital synthesizers** (DDS), where `din` is the frequency
  word and `acc` is the phase accumulator.

A counter is a special case: an accumulator with `din = 1`. An adder
combined with a register is the general case: every clock edge, the
register is updated with the sum of its previous value and `din`.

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
ACCUMULATOR\
├── accumulator.v          Design module (parameterizable)
├── tb_accumulator.v       Testbench (8-bit instance)
├── accumulator.ocxproj    OpenCircuitX project file
└── README.md              This file
```

The `.ocxproj` file tells OpenCircuitX:

- which language is used;
- which files belong to the project;
- which file is the simulation top level;
- how long the simulation should run.

**Open the project through `accumulator.ocxproj`.** Do not open the `.v`
files on their own, because the project file defines the relationship
between the design and the testbench.

---

## Architecture of each file

### `accumulator.v`

This is the design under test. It is a **single module with a
parameter**:

```verilog
module accumulator #(
    parameter WIDTH = 8
)(
    input  wire             clk,
    input  wire             rst,
    input  wire             en,
    input  wire [WIDTH-1:0] din,
    output reg  [WIDTH-1:0] acc
);
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            acc <= {WIDTH{1'b0}};
        end else if (en) begin
            acc <= acc + din;
        end
    end
endmodule
```

Key points:

- **`parameter WIDTH = 8`**: declares a parameter with a default value
  of 8. The accumulator works at any width (4, 8, 16, 32, ...).
- **`din` and `acc` are `[WIDTH-1:0]` buses**: the data input and the
  accumulator register are both WIDTH bits wide.
- **`acc` is `output reg`**: because it is assigned inside an `always`
  block.
- **`always @(posedge clk or posedge rst)`**: the sensitivity list
  includes both the clock edge (for the synchronous update) and the
  reset edge (for the asynchronous clear).
- **`if (rst) acc <= {WIDTH{1'b0}};`**: the reset branch. The
  `{WIDTH{1'b0}}` is a **replication**: it creates a WIDTH-bit vector
  of zeros. This works at any WIDTH, unlike `4'b0000` which is fixed
  at 4 bits. (The simpler `acc <= 0;` also works, because the literal
  `0` is automatically sized to the width of `acc`; the replication is
  shown here for didactic purposes.)
- **`else if (en) acc <= acc + din;`**: the accumulate branch. `acc` is
  read, added to `din`, and written back. The addition is performed at
  WIDTH bits, so the result is truncated to WIDTH bits if it overflows
  — the accumulator **wraps around**.
- **`else` branch omitted**: when `en = 0`, no assignment is performed,
  so `acc` **holds** its previous value. This is the standard idiom for
  a synchronous enable.

The non-blocking assignment `<=` is used throughout, as is standard for
sequential logic.

#### Why no carry-out?

Unlike the `adder_param` example, the accumulator has **no `cout`
output**. The accumulator is not meant to report the overflow; it simply
discards it. The next value of `acc` is the low WIDTH bits of
`acc + din`, and any bit beyond that is lost.

For applications that need to detect the overflow (for example, a
saturating accumulator in an audio DSP), you would add a `cout` or
`overflow` output and inspect it. In this example the focus is on the
register-update behavior, not on the overflow flag.

#### Why `{WIDTH{1'b0}}`?

The Verilog **replication operator** `{N{expr}}` creates a vector by
concatenating `N` copies of `expr`. For example:

- `{4{1'b0}}` = `4'b0000`
- `{8{1'b0}}` = `8'b0000_0000`
- `{WIDTH{1'b0}}` = a WIDTH-bit zero, for any WIDTH

This is one of the ways to write a "zero of any width" in Verilog. The
other common form is simply `0`, which is context-sized to the width of
the target:

```verilog
acc <= 0;              // also works: 0 is extended to WIDTH bits
acc <= {WIDTH{1'b0}};  // explicit: WIDTH zeros
```

Both are correct. `{WIDTH{1'b0}}` is shown here because it is explicit
and matches the pattern used in many industrial RTL codebases.

### `tb_accumulator.v`

This is the testbench. It has no ports and is not intended to be
synthesized. Its purpose is to generate stimulus and record waveforms.

It contains:

1. **Clock generator**:
   ```verilog
   always #5 clk = ~clk;
   ```
   This produces a square wave with a period of 10 ns (100 MHz). The
   clock runs for the entire simulation.

2. **Initial values**: `clk = 0`, `rst = 1`, `en = 0`, `din = 0`.

3. **Waveform dump**:
   ```verilog
   $dumpfile("tb_accumulator.vcd");
   $dumpvars(0, tb_accumulator);
   ```
   Required for the OpenCircuitX Waveform tab.

4. **Stimulus sequence**: **fourteen slots of 10 ns each** (total
   140 ns). Each slot is exactly one clock period, so there is exactly
   one rising edge per slot. Stimulus changes happen at the **falling**
   edge (t = 0, 10, 20, ...), which means the rising edge inside each
   slot (t = 5, 15, 25, ...) sees the new values.

The testbench declares:

- `reg clk, rst, en;` for the three control inputs.
- `reg [7:0] din;` for the 8-bit data input.
- `wire [7:0] acc;` for the 8-bit accumulator output.

The testbench instantiates the design as `DUT`:

```verilog
accumulator #(.WIDTH(8)) DUT (
    .clk (clk),
    .rst (rst),
    .en  (en),
    .din (din),
    .acc (acc)
);
```

The simulation ends at `$finish`, which occurs at 140 ns.

#### Why 10 ns slots instead of 20 ns?

In previous examples (counter, adder), the stimulus was held for 20 ns.
The reason was to see two clock edges per slot, which is useful when
observing how a counter increments or how a bus changes over time.

For the accumulator, the interesting events are **one per clock edge**:
each edge adds `din` to `acc`. Holding the stimulus for one clock period
(10 ns) makes the correspondence between "slot" and "accumulation" one
to one:

- one slot = one clock edge = one addition.

This makes the expected-result table much easier to read, and makes the
wrap-around behavior easier to spot (each slot's value of `acc` is
visible at the end of the slot, then the next slot begins).

### `accumulator.ocxproj`

This is an INI-style OpenCircuitX project file. The important fields
are:

```ini
[Language]
Primary=Verilog
VerilogStandard=2001

[Files]
Count=2
File0=accumulator.v
File1=tb_accumulator.v

[Simulation]
TopEntity=tb_accumulator
RunTime=200ns
TimeResolution=1ns
```

Key points:

- `Primary=Verilog` selects the Verilog toolchain.
- `File0` is the design file.
- `File1` is the testbench.
- `TopEntity=tb_accumulator` tells OpenCircuitX to simulate the
  testbench, not the design module directly.
- `RunTime=200ns` is the maximum simulation time. The testbench calls
  `$finish` at 140 ns, so the effective end is driven by `$finish`.
  `RunTime=200ns` leaves margin beyond the 140 ns of stimulus.

### `README.md`

This file explains the example, the files, the expected result and the
execution procedure.

---

## How the accumulator works

The accumulator computes, on each rising clock edge (when `en = 1`):

```text
acc_next = (acc + din) mod 2^WIDTH
```

The result is truncated to WIDTH bits, which implements modulo-2^WIDTH
arithmetic. For WIDTH = 8, the operation is modulo 256:

- `200 + 50 = 250` → `acc = 250`
- `250 + 10 = 260` → `acc = 4` (`260 mod 256 = 4`)
- `255 + 1 = 256` → `acc = 0` (`256 mod 256 = 0`)

The `rst` signal overrides everything: when it is high, `acc` is cleared
to `0` **immediately**, regardless of the clock or `en`. This is the same
asynchronous reset pattern used in the `counter_4bits` example.

The `en` signal controls whether the accumulator advances or holds:

- `en = 1`: on the next rising clock edge, `acc` becomes `acc + din`.
- `en = 0`: `acc` stays at its current value. The clock keeps running,
  and `din` keeps changing, but the accumulator ignores both.

### Accumulator vs. counter vs. adder

The accumulator is the "union" of the counter and the adder:

| Block | Sequential? | Arithmetic? | Result |
|---|---|---|---|
| Adder | No | Yes (`+`) | `sum = a + b + cin` (combinational) |
| Counter | Yes | Implicit (`+1`) | `q <= q + 1` (hardcoded increment) |
| Accumulator | Yes | Yes (`+`) | `acc <= acc + din` (increment is an input) |

The counter is a special case of the accumulator with `din = 1`
(hardcoded). The adder is what the accumulator uses, combined with a
register. The accumulator is therefore the natural composition of the
two previous examples.

### Wrap-around vs. overflow

The accumulator **truncates** the addition to WIDTH bits. It does not
have a `cout` or `overflow` output. The behavior is:

- "Modulo-2^WIDTH" arithmetic: the result is the low WIDTH bits of
  `acc + din`.
- If `acc + din ≥ 2^WIDTH`, the high bit(s) are discarded silently.

This is the correct behavior for applications where the accumulator
represents a **phase** (DDS) or a **position** on a circle (angle) —
the wrap-around is a feature, not a bug.

For applications where overflow must be **detected**, add a `cout`
output and expose it:

```verilog
output reg cout

always @(posedge clk or posedge rst) begin
    if (rst) begin
        acc  <= 0;
        cout <= 1'b0;
    end else if (en) begin
        {cout, acc} <= acc + din;   // cout = 1 if the addition overflowed
    end
end
```

This variant is a "saturating" or "detecting" accumulator. It is out of
scope for this example, but it is a natural next step.

---

## How to run the example in OpenCircuitX

1. Start OpenCircuitX.
2. Select **Open Project**.
3. Navigate to:
   ```text
   C:\verilog\ACCUMULATOR\accumulator.ocxproj
   ```
4. Open the project.
5. Open `tb_accumulator.v` in the HDL Editor if it is not already
   active.
6. Press **F6** to run the simulation.

OpenCircuitX will:

- pass the project Verilog files to Icarus Verilog;
- compile the parameterized accumulator and the testbench;
- run the simulation with `vvp`;
- load the generated VCD waveform data;
- switch to the **Waveform** tab.

---

## Expected result

The simulation runs from 0 ns to 140 ns.

| Slot | Time (ns) | `rst` | `en` | `din` | `acc` at end of slot |
|---:|---:|---:|---:|---:|---:|
| 0 | 0 – 10 | 1 | 0 | 0 | **0** (reset) |
| 1 | 10 – 20 | 0 | 1 | 5 | **5** |
| 2 | 20 – 30 | 0 | 1 | 10 | **15** |
| 3 | 30 – 40 | 0 | 1 | 20 | **35** |
| 4 | 40 – 50 | 0 | 0 | 100 | **35** (hold, en = 0) |
| 5 | 50 – 60 | 0 | 1 | 5 | **40** |
| 6 | 60 – 70 | 0 | 1 | 15 | **55** |
| 7 | 70 – 80 | 0 | 1 | 25 | **80** |
| 8 | 80 – 90 | 0 | 1 | 40 | **120** |
| 9 | 90 – 100 | 0 | 1 | 60 | **180** |
| 10 | 100 – 110 | 0 | 1 | 75 | **255** (max 8-bit) |
| 11 | 110 – 120 | 0 | 1 | 1 | **0** (wrap: 255 + 1 = 256) |
| 12 | 120 – 130 | 1 | 0 | 0 | **0** (reset) |
| 13 | 130 – 140 | 0 | 1 | 1 | **1** |

The three key behaviors to observe are:

1. **Accumulation (slots 1–3)**: `acc` grows from 0 to 5 to 15 to 35,
   one addition per clock edge. This is the core accumulator behavior.

2. **Hold (slot 4)**: when `en = 0`, `acc` stays at 35 even though
   `din = 100`. The clock is still ticking and `din` is still changing,
   but the accumulator ignores both. This is the synchronous enable.

3. **Wrap-around (slots 10–11)**: `acc` reaches the maximum 8-bit value
   (255) at the end of slot 10. In slot 11, `din = 1` and `en = 1`,
   so the addition is `255 + 1 = 256`, which in 8 bits is `0`. The
   accumulator wraps from 255 to 0 in a single clock edge. This is
   modulo-256 arithmetic.

4. **Reset (slot 12)**: `rst = 1` clears `acc` to 0. The reset is
   **asynchronous**: it takes effect at the moment `rst` rises, not on
   the next clock edge.

At the end of the simulation (140 ns), `acc = 1`.

In the Waveform tab, add or inspect these signals:

```text
clk
rst
en
din
acc
```

Because `din` and `acc` are buses of 8 bits, the waveform viewer will
show them either as an 8-bit value or expanded into individual bits
(`acc[0]`, `acc[1]`, ...). The key point is that `acc` changes **only**
on rising clock edges (or on the asynchronous reset), and follows the
values in the table above.

---

## Comparison with the previous examples

This example is the **composition** of the two most relevant previous
examples: the counter and the adder. The main differences are:

- **Both sequential and arithmetic**: `acc <= acc + din` combines the
  register update (from the counter) with the addition (from the adder).
- **Data input instead of hardcoded increment**: `din` is a WIDTH-bit
  input, not the constant `1`.
- **No carry-out**: the accumulator truncates silently, unlike the
  adder which exposes `cout`.
- **Parameterizable width**: `WIDTH` parameter with default 8, but
  instantiated with `#(.WIDTH(8))` for clarity.
- **Shorter stimulus slots**: 10 ns (one clock edge per slot) instead
  of 20 ns, because the interesting event is the register update at
  each edge.

| Aspect | COUNTER_4BITS | ADDER_PARAM | ACCUMULATOR |
|---|---|---|---|
| Design file | `counter_4bits.v` | `adder_param.v` | `accumulator.v` |
| Logic type | Sequential | Combinational | **Sequential + combinational** |
| Clock | Yes | No | **Yes** |
| Reset | Yes (async) | No | **Yes (async)** |
| Enable | Yes | No | **Yes** |
| Increment | `+1` hardcoded | `+ b + cin` (combinational) | **`+ din` (input)** |
| Data input | None | `a`, `b` (buses) | **`din` (bus)** |
| Output | `q` (bus) | `sum` (bus) + `cout` | **`acc` (bus)** |
| Carry-out | No | Yes | **No (truncates)** |
| Parameterizable | No | Yes | **Yes** |
| Stimulus duration | 320 ns | 140 ns | **140 ns** |
| `RunTime` | 400 ns | 200 ns | **200 ns** |

A useful exercise is to compare the accumulator with the counter:

- If `din` is tied to `1` in the testbench, the accumulator behaves like
  a counter with width WIDTH. Running the COUNTER_4BITS stimulus against
  an 8-bit accumulator with `din = 1` should give the same values as the
  counter, extended to 8 bits.
- If `din` is tied to `0`, the accumulator never changes (it holds its
  initial value).

A second useful exercise is to compare the accumulator with the adder:

- The accumulator adds `acc` to `din` on each clock edge, so the
  sequence of `acc` values is the cumulative sum of the `din` sequence.
  For example, the sequence of `din` values `5, 10, 20` produces
  `acc = 5, 15, 35`. This is exactly the definition of an accumulator.

---

## Generated files

After pressing **F6**, Icarus Verilog creates:

```text
tb_accumulator.vcd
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

### Compilation error: `WIDTH` not a valid parameter

Check that the module header uses the `#( ... )` parameter port list
syntax:

```verilog
module accumulator #(
    parameter WIDTH = 8
)( ... );
```

### Compilation error: port width mismatch

When you instantiate with `#(.WIDTH(8))`, the port widths are 8 bits.
You must connect signals of the right width:

```verilog
accumulator #(.WIDTH(8)) DUT (
    .din (din),   // din must be [7:0]
    .acc (acc),   // acc must be [7:0]
    ...
);
```

If you connect a 4-bit signal to an 8-bit port (or vice versa), Verilog
will emit a width-mismatch warning or error.

### The Waveform tab is empty

Check the following:

1. The testbench contains:
   ```verilog
   $dumpfile("tb_accumulator.vcd");
   $dumpvars(0, tb_accumulator);
   ```
2. The simulation actually ran to completion.
3. The file `tb_accumulator.vcd` exists in the project folder.
4. `tb_accumulator` is set as the simulation top level in the project
   file.

### The simulation stops immediately

Make sure the project is opened through `accumulator.ocxproj`, not by
opening only `accumulator.v`. The project file sets
`TopEntity=tb_accumulator`, which is required for the testbench to run.

### `acc` does not change at all

Check that `en` is high during the accumulation phase. In the testbench,
`en` is asserted in slots 1, 2, 3, 5, 6, 7, 8, 9, 10, 11 and 13. If
`en` is low from the start, `acc` will stay at 0.

### `acc` changes on the wrong clock edge

Check that the `always` block uses `posedge clk` (rising edge). If you
wrote `negedge clk`, the accumulator would increment on the falling edge
instead.

### `acc` does not reset immediately when `rst` goes high

Check that the sensitivity list includes `posedge rst`:

```verilog
always @(posedge clk or posedge rst)
```

If you wrote only `always @(posedge clk)`, the reset would be
**synchronous** and would only take effect on the next rising clock
edge.

### `acc` wraps at the wrong value

Check that `acc` is declared as `output reg [WIDTH-1:0] acc` and that
the instance is created with the intended `WIDTH`. For `WIDTH = 8`,
the accumulator wraps from 255 to 0. For `WIDTH = 4`, it wraps from 15
to 0.

### `acc` does not wrap at all

Check that the addition is performed at WIDTH bits. If `acc + din` is
evaluated at a wider width (for example, because the target of the
assignment is wider than WIDTH bits), the high bits will not be
discarded. In this example the target is `acc` (WIDTH bits), so the
truncation is automatic. Do not add a `cout` or widen the target unless
you want to detect the overflow.

### The simulation ends at 140 ns, not 200 ns

That is expected. The testbench calls `$finish` after the fourteen
stimulus slots (14 × 10 ns = 140 ns). The `RunTime=200ns` in the project
file is only the maximum allowed time; the effective end is driven by
`$finish`.

---

## Optional: command-line verification

If Icarus Verilog is available on your `PATH`, you can also verify the
example outside OpenCircuitX:

```bat
cd C:\verilog\ACCUMULATOR
iverilog -g2012 -o accumulator_sim.vvp accumulator.v tb_accumulator.v
vvp accumulator_sim.vvp
```

This should produce `tb_accumulator.vcd` in the same folder.

---

## Summary

This example demonstrates the complete Verilog simulation flow in
OpenCircuitX, and it is the first example that combines **sequential
logic** with **arithmetic** in a single block:

```text
accumulator.v  +  tb_accumulator.v
        │
        ▼
   Icarus Verilog
        │
        ▼
   tb_accumulator.vcd
        │
        ▼
 OpenCircuitX Waveform tab
```

Expected result: on each rising clock edge with `en = 1`, `acc` is
updated to `acc + din`, truncated to WIDTH bits. If `en = 0`, `acc`
holds. If `rst = 1`, `acc` is cleared asynchronously. The example
shows the full lifecycle of an accumulator: reset → accumulate → hold
→ wrap → reset → accumulate.