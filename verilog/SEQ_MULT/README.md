# OpenCircuitX Verilog Example: Sequential Multiplier (Control Unit + Datapath)

## Overview

This is a complete OpenCircuitX example that demonstrates the classic
**control unit + datapath** architecture of a digital system:

- a **control unit** (a finite state machine) that manages the
  sequence of operations;
- a **datapath** (registers + adder) that performs the arithmetic;
- the **interaction** between them: the control unit's next-state
  depends on a datapath signal (`count == 1`), and the datapath's
  registers are updated based on the control unit's state.

The design is a **sequential multiplier** that computes:

```text
p_out = a_in * b_in
```

where `a_in` and `b_in` are `WIDTH`-bit unsigned numbers and `p_out` is
`2*WIDTH` bits. The multiplication is done with the classic
**shift-and-add** algorithm in `WIDTH` iterations, using a single adder.

The **control unit** (FSM) has three states: `S_IDLE`, `S_RUN`,
`S_DONE`. The **datapath** has three registers (`A`, `B`, `p_out`) and
an implicit adder (`p_out + A`).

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
SEQ_MULT\
├── seq_mult.v          Design module (control unit + datapath)
├── tb_seq_mult.v       Testbench
├── seq_mult.ocxproj    OpenCircuitX project file
└── README.md           This file
```

The `.ocxproj` file tells OpenCircuitX:

- which language is used;
- which files belong to the project;
- which file is the simulation top level;
- how long the simulation should run.

**Open the project through `seq_mult.ocxproj`.** Do not open the `.v`
files on their own, because the project file defines the relationship
between the design and the testbench.

---

## Architecture of each file

### `seq_mult.v`

This is the design under test. It is a **single module** that contains
both the control unit and the datapath:

```verilog
module seq_mult #(
    parameter WIDTH = 4
)(
    input  wire                 clk,
    input  wire                 rst,
    input  wire                 start,
    input  wire [WIDTH-1:0]     a_in,
    input  wire [WIDTH-1:0]     b_in,
    output reg  [2*WIDTH-1:0]   p_out,
    output wire                 busy,
    output wire                 done
);
    ...
endmodule
```

Key points:

- **`WIDTH`** is a `parameter`. The default is 4, but the design works
  for any width (4, 8, 16, ...). The testbench uses `WIDTH = 4`.
- **`start`** is a level-sensitive trigger. The multiplication begins
  when `start = 1` while the FSM is in `S_IDLE`.
- **`p_out`** is a `2*WIDTH`-bit register that holds the result.
- **`busy`** is high during `S_RUN` (multiplication in progress).
- **`done`** is high during `S_DONE` (result ready).

The module contains **three `always` blocks** and **two `assign`
statements**:

| Block | Type | Purpose |
|---|---|---|
| `always @(posedge clk or posedge rst)` (state) | Sequential | Updates the state register `state` |
| `always @(*)` (next-state) | Combinational | Computes `next_state` from `state`, `start`, `count` |
| `always @(posedge clk or posedge rst)` (datapath) | Sequential | Updates `A`, `B`, `p_out`, `count` |
| `assign busy` | Continuous | Status output: `state == S_RUN` |
| `assign done` | Continuous | Status output: `state == S_DONE` |

This is the classic **control unit + datapath** separation:

- **Control unit**: the state register and the next-state logic. It
  decides when to load, iterate, and finish.
- **Datapath**: the `A`, `B`, `p_out`, `count` registers and the
  implicit adder `p_out + A`. It performs the actual arithmetic.

The **interaction** is through:

- `count` (from datapath to control unit): the transition
  `S_RUN -> S_DONE` happens when `count == 1`;
- `state` (from control unit to datapath): the datapath registers are
  updated based on the current state (`S_IDLE && start` for load,
  `S_RUN` for iteration).

### `tb_seq_mult.v`

This is the testbench. It has no ports and is not intended to be
synthesized. Its purpose is to generate stimulus and record waveforms.

It contains:

1. **Clock generator**:
   ```verilog
   always #5 clk = ~clk;
   ```
   Period 10 ns (100 MHz).

2. **Initial values**: `clk = 0`, `rst = 1`, `start = 0`, `a_in = 0`,
   `b_in = 0`.

3. **Waveform dump**:
   ```verilog
   $dumpfile("tb_seq_mult.vcd");
   $dumpvars(0, tb_seq_mult);
   ```
   Required for the OpenCircuitX Waveform tab.

4. **Stimulus**: five test cases, each triggered by a `start` pulse.
   The testbench waits for `done` to go high (using `@(posedge done)`),
   prints the result with `$display`, drops `start`, waits for `done`
   to go low (`@(negedge done)`), and proceeds to the next test.

The testbench uses **event-based waits** (`@(posedge done)`,
`@(negedge done)`) instead of fixed delays. This is more robust: the
testbench adapts to the actual timing of the design, and it works for
any `WIDTH`.

The five test cases are:

| Test | `a_in` | `b_in` | Expected `p_out` |
|---:|---:|---:|---:|
| 1 | 3 | 5 | 15 |
| 2 | 7 | 7 | 49 |
| 3 | 15 | 15 | 225 (max for 4-bit) |
| 4 | 0 | 15 | 0 |
| 5 | 1 | 1 | 1 |

The results are printed in the console (Icarus Verilog output) via
`$display`. In OpenCircuitX, the output is visible in the output panel
(the **Output** tab, next to the waveform).

### `seq_mult.ocxproj`

This is an INI-style OpenCircuitX project file. The important fields
are:

```ini
[Language]
Primary=Verilog
VerilogStandard=2001

[Files]
Count=2
File0=seq_mult.v
File1=tb_seq_mult.v

[Simulation]
TopEntity=tb_seq_mult
RunTime=400ns
TimeResolution=1ns
```

Key points:

- `Primary=Verilog` selects the Verilog toolchain.
- `File0` is the design file.
- `File1` is the testbench.
- `TopEntity=tb_seq_mult` tells OpenCircuitX to simulate the testbench,
  not the design module directly.
- `RunTime=400ns` is the maximum simulation time. The testbench calls
  `$finish` at approximately 310 ns, so the effective end is driven by
  `$finish`.

### `README.md`

This file explains the example, the files, the expected result and the
execution procedure.

---

## How the sequential multiplier works

The **shift-and-add** algorithm multiplies two `WIDTH`-bit unsigned
numbers by repeatedly adding a shifted copy of the multiplicand:

```text
P = 0; A = {0..0, a_in}; B = b_in; count = WIDTH
for i = 0 to WIDTH-1:
    if B[0] == 1: P = P + A
    A = A << 1
    B = B >> 1
    count = count - 1
result = P
```

In words:

- `A` starts as the multiplicand, zero-extended to `2*WIDTH` bits.
- `B` starts as the multiplier.
- On each iteration, if the **least significant bit of `B`** is 1,
  `A` is added to the product `P`.
- `A` is shifted left (so the next addition will be at the next bit
  position).
- `B` is shifted right (so the next bit of the multiplier becomes the
  new least significant bit).
- The iteration counter `count` is decremented.
- After `WIDTH` iterations, `P` is the full product.

### Example: 3 × 5 = 15

For `WIDTH = 4`, `a_in = 3`, `b_in = 5`:

| Iteration | `B` | `B[0]` | `A` (dec) | `P` after | `count` |
|---:|---:|---:|---:|---:|---:|
| (load) | 5 (0101) | — | 3 | 0 | 4 |
| 1 | 5 (0101) | 1 | 3 | 3 | 3 |
| 2 | 2 (0010) | 0 | 6 | 3 | 2 |
| 3 | 1 (0001) | 1 | 12 | 15 | 1 |
| 4 | 0 (0000) | 0 | 24 | 15 | 0 |

After 4 iterations, `P = 15 = 3 * 5`. Correct.

### Control unit + datapath separation

The design is organized into two parts:

**Control unit** (FSM):

- `state` (2 bits) encodes the current state: `S_IDLE`, `S_RUN`,
  `S_DONE`.
- `next_state` is computed from `state`, `start`, and `count`.
- The FSM transitions:
  - `S_IDLE -> S_RUN` when `start = 1`;
  - `S_RUN -> S_DONE` when `count == 1` (i.e. after the last
    iteration);
  - `S_DONE -> S_IDLE` when `start = 0`.

**Datapath**:

- `A` (2×WIDTH bits): multiplicand, shifted left each iteration.
- `B` (WIDTH bits): multiplier, shifted right each iteration.
- `p_out` (2×WIDTH bits): accumulator / product register.
- `count` (COUNT_WIDTH bits): iteration counter, decremented each
  iteration.
- An implicit **adder** (`p_out + A`) is used in the `S_RUN` state when
  `B[0] = 1`.

**Interaction**:

- From datapath to control unit: `count == 1` is used by the next-state
  logic. This is the "**status**" signal of the datapath.
- From control unit to datapath: `state` determines what the datapath
  does. In `S_IDLE && start`, it loads; in `S_RUN`, it iterates. This
  is the "**control**" signal.

This is the fundamental pattern of every digital system: a control unit
that sequences the operations and a datapath that executes them.

### Why "sequential"?

The multiplier is **sequential** because it uses multiple clock cycles
(one per bit of the multiplier) to compute the product. This is in
contrast to a **combinational** multiplier (array multiplier), which
computes the product in a single cycle using `WIDTH` adders in parallel.

The trade-off is:

| Aspect | Sequential | Combinational |
|---|---|---|
| Latency | `WIDTH` cycles + load + done | 1 cycle |
| Area | 1 adder, 3 registers | `WIDTH` adders (or `WIDTH`×WIDTH AND gates + adder tree) |
| Clock frequency | Higher (shorter critical path) | Lower (longer critical path) |
| Power | Lower (fewer transitions) | Higher |
| Use case | Resource-constrained designs | High-throughput designs |

The sequential multiplier is the classic example of **"time-multiplexing"** a
resource: one adder reused over `WIDTH` cycles instead of `WIDTH`
adders used in parallel.

### Timing of a multiplication

For `WIDTH = 4`, a complete multiplication takes:

- **1 cycle** for load (`S_IDLE -> S_RUN`);
- **4 cycles** for iteration (`S_RUN` × 4);
- **1 cycle** for done (`S_DONE`).

Total: **6 clock cycles** (60 ns at 10 ns/cycle). The `busy` output is
high for 4 cycles, and `done` is high for 1 cycle.

The exact timing of a test:

| Time (ns) | Event |
|---:|---|
| 0 – 12 | Reset (`rst = 1`) |
| 15 | Posedge: load (`state` becomes `S_RUN`) |
| 25 | Posedge: iteration 1 |
| 35 | Posedge: iteration 2 |
| 45 | Posedge: iteration 3 |
| 55 | Posedge: iteration 4, `state` becomes `S_DONE`, `done` = 1, `p_out` = final |
| 65 | Posedge: `state` becomes `S_IDLE`, `done` = 0 |

For `WIDTH = 4`, the total from `start` to `done` is 40 ns (4 cycles
of iteration + 1 cycle of load).

---

## How to run the example in OpenCircuitX

1. Start OpenCircuitX.
2. Select **Open Project**.
3. Navigate to:
   ```text
   C:\verilog\SEQ_MULT\seq_mult.ocxproj
   ```
4. Open the project.
5. Open `tb_seq_mult.v` in the HDL Editor if it is not already active.
6. Press **F6** to run the simulation.

OpenCircuitX will:

- pass the project Verilog files to Icarus Verilog;
- compile the `seq_mult` module and the testbench;
- run the simulation with `vvp`;
- load the generated VCD waveform data;
- switch to the **Waveform** tab.

The `$display` outputs from the testbench are visible in the **Output**
panel (bottom of the window, next to the waveform).

---

## Expected result

The simulation runs from 0 ns to approximately 310 ns.

### Console output (`$display`)

The testbench prints one line per test:

```text
Test 1: 3 * 5 = 15 (expected 15)
Test 2: 7 * 7 = 49 (expected 49)
Test 3: 15 * 15 = 225 (expected 225)
Test 4: 0 * 15 = 0 (expected 0)
Test 5: 1 * 1 = 1 (expected 1)
```

If all five lines match the expected values, the multiplier is working
correctly.

### Waveform

In the Waveform tab, add or inspect these signals:

```text
clk
rst
start
a_in
b_in
p_out
busy
done
```

The key events to observe are:

- `busy` goes high during the 4 iteration cycles of each test;
- `done` goes high for 1 cycle at the end of each test;
- `p_out` holds the final result when `done` is high;
- `start` pulses briefly at the beginning of each test;
- `p_out` is updated on each iteration where `B[0] == 1` (the
  intermediate sums are visible).

### Detailed timing of test 1 (3 × 5 = 15)

| Time (ns) | `state` | `count` | `A` | `B` | `p_out` | `busy` | `done` |
|---:|---|---:|---:|---:|---:|---:|---:|
| 0 – 15 | `S_IDLE` | 0 | 0 | 0 | 0 | 0 | 0 |
| 15 – 25 | `S_RUN` | 4 | 3 | 5 | 0 | 1 | 0 |
| 25 – 35 | `S_RUN` | 3 | 6 | 2 | 3 | 1 | 0 |
| 35 – 45 | `S_RUN` | 2 | 12 | 1 | 3 | 1 | 0 |
| 45 – 55 | `S_RUN` | 1 | 24 | 0 | 15 | 1 | 0 |
| 55 – 65 | `S_DONE` | 0 | 48 | 0 | 15 | 0 | **1** |
| 65+ | `S_IDLE` | 0 | 48 | 0 | 15 | 0 | 0 |

The final result is `p_out = 15` during `S_DONE`. The `done` signal is
high for exactly one clock cycle.

---

## Comparison with the previous examples

This example is the **integration** of the two main themes of the
previous examples:

- the **FSM** (from `FSM_101` and `FSM_ALU_CTRL`) — but now the FSM is
  a **control unit** that manages a multi-cycle operation;
- the **datapath** with registers and an adder (from `ACCUMULATOR`,
  `ALU_PARAM`) — but now the registers are **managed** by the control
  unit, not free-running.

The main new feature is the **separation between control unit and
datapath**, which is the architectural pattern of every digital system.

| Aspect | FSM_ALU_CTRL | SEQ_MULT |
|---|---|---|
| Design file | `fsm_alu_ctrl.v` | `seq_mult.v` |
| Sub-module instantiation | `alu_param` | none (inline adder) |
| FSM states | 2 (`S_CHECK`, `S_ADD`) | **3** (`S_IDLE`, `S_RUN`, `S_DONE`) |
| Datapath registers | `acc` | **`A`, `B`, `p_out`, `count`** |
| Count-based transition | no | **yes** (`count == 1`) |
| Register width | `WIDTH` bits | **`2*WIDTH` bits (A, p_out)** |
| Latency | 2 cycles per update | **`WIDTH + 2` cycles per multiplication** |
| Outputs | `acc`, `busy` | **`p_out`, `busy`, `done`** |
| Testbench style | fixed delays | **event-based (`@(posedge done)`)** |
| Console output | none | **`$display` per test** |

A useful exercise is to compare the `p_out` waveforms of the
`SEQ_MULT` example with the `$display` output: each `done` pulse should
coincide with `p_out` holding the correct product.

---

## Generated files

After pressing **F6**, Icarus Verilog creates:

```text
tb_seq_mult.vcd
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

### Compilation error: `$clog2` not supported

The `COUNT_WIDTH` localparam uses `$clog2(WIDTH + 1)`. This function is
part of Verilog-2005 and SystemVerilog. Icarus Verilog with `-g2012` or
`-g2005` supports it.

If your Icarus Verilog version does not support `$clog2`, replace:

```verilog
localparam COUNT_WIDTH = $clog2(WIDTH + 1);
```

with a fixed width, for example:

```verilog
localparam COUNT_WIDTH = WIDTH + 1;
```

This uses `WIDTH + 1` bits for the counter, which is more than needed
but always works.

### The simulation hangs (never reaches `$finish`)

This usually means the testbench is waiting for `@(posedge done)` that
never happens. Check:

1. The FSM actually reaches `S_DONE`. Verify that `count == 1` is
   reached after `WIDTH` iterations.
2. `done` is assigned to `(state == S_DONE)`.
3. The `start` signal is high when the FSM is in `S_IDLE`. If `start` is
   never asserted, the FSM stays in `S_IDLE`.

A common mistake is to forget the `start` signal: without it, the FSM
never leaves `S_IDLE`.

### `p_out` is wrong

Check the shift-and-add algorithm:

- `A` starts as `{WIDTH'b0, a_in}` (zero-extended).
- Each iteration: if `B[0]`, `p_out <= p_out + A`; `A <= A << 1`;
  `B <= B >> 1`.
- After `WIDTH` iterations, `p_out` is the product.

If `p_out` is wrong, check each iteration in the waveform: `A` should
be doubling each cycle, `B` should be halving, and `p_out` should
accumulate the correct partial sums.

### `done` never goes high

Check that the next-state logic for `S_RUN` correctly transitions to
`S_DONE` when `count == 1`:

```verilog
S_RUN: if (count == 1) next_state = S_DONE;
```

If you wrote `count == 0`, the transition would happen one cycle too
late (after the last iteration, when `count` has already been
decremented to 0). The correct condition is `count == 1` **before** the
decrement.

### `p_out` is not updated on the last iteration

Check that the datapath update for `S_RUN` includes the last iteration.
The last iteration happens when `count == 1` (before the decrement). In
that cycle, `state == S_RUN`, so the iteration happens AND the state
transitions to `S_DONE`. Both should happen in the same clock edge.

### The testbench uses `@(posedge done)` and hangs

This usually means `done` never goes high. See the troubleshooting
above.

If `done` does go high but the testbench hangs, check that
`@(negedge done)` is also reached. This requires `start` to be 0 when
the FSM is in `S_DONE`, so that the FSM transitions back to `S_IDLE`.

In the testbench, `start` is set to 0 after `@(posedge done)` (with
`#1` delay). Make sure this is done before the next clock edge.

### `$display` output does not appear

`$display` writes to stdout. In OpenCircuitX, this is usually shown in
the **Output** panel (bottom of the window). If you do not see it, check
that:

1. The testbench contains the `$display` statements.
2. The simulation actually ran to completion.
3. The Output panel is visible (not hidden behind other tabs).

If the output panel is not visible, try resizing the OpenCircuitX
window or looking for a tab labeled "Output" or "Console".

### `RunTime=400ns` is not enough

For `WIDTH = 4`, the testbench takes about 310 ns to complete all five
tests. If you increase `WIDTH` (for example to 8), the time per test
increases by 4 cycles (40 ns), and the total simulation time increases
accordingly. Adjust `RunTime` in the `.ocxproj` file if needed.

For `WIDTH = 8`, five tests would take about 5 × 90 ns = 450 ns plus
reset and margins, so `RunTime=600ns` would be safer.

---

## Optional: command-line verification

If Icarus Verilog is available on your `PATH`, you can also verify the
example outside OpenCircuitX:

```bat
cd C:\verilog\SEQ_MULT
iverilog -g2012 -o seq_mult_sim.vvp seq_mult.v tb_seq_mult.v
vvp seq_mult_sim.vvp
```

This should produce `tb_seq_mult.vcd` in the same folder and print the
five test results to the console.

---

## Summary

This example demonstrates the complete Verilog simulation flow in
OpenCircuitX, and it is the first example that uses the **control unit
+ datapath** architecture:

```text
seq_mult.v  +  tb_seq_mult.v
        │
        ▼
   Icarus Verilog
        │
        ▼
   tb_seq_mult.vcd
       