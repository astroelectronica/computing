# OpenCircuitX Verilog Example: FSM-Controlled Conditional Accumulator

## Overview

This is a complete OpenCircuitX example that demonstrates:

- combining a **finite state machine (FSM)** with an **ALU**;
- using **ALU flags** (`carry` = borrow) to decide the next FSM state;
- the **control unit + datapath** pattern that is the basis of any
  processor;
- instantiating a **sub-module** (`alu_param`) inside another module
  (`fsm_alu_ctrl`);
- using the two-always-block FSM template together with a combinational
  ALU;
- running a simulation from OpenCircuitX with **F6** and inspecting the
  result in the **Waveform** tab.

The design is a **conditional accumulator**: it adds `din` to `acc`, but
**only when `acc < din`** (unsigned comparison). The comparison is
performed by the ALU in SUB mode; the borrow flag (`carry`) tells the FSM
whether the condition is true.

```text
S_CHECK : ALU computes acc - din (SUB).
          If carry = 1 (i.e. acc < din), go to S_ADD.
          Else stay in S_CHECK.
S_ADD   : ALU computes acc + din (SUM).
          acc <= ALU.y.
          Go back to S_CHECK.
```

`busy` is high while the FSM is in `S_ADD`, i.e. during the cycle in
which the addition is actually performed.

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
FSM_ALU_CTRL\
├── fsm_alu_ctrl.v          Design file (two modules: alu_param, fsm_alu_ctrl)
├── tb_fsm_alu_ctrl.v       Testbench
├── fsm_alu_ctrl.ocxproj    OpenCircuitX project file
└── README.md               This file
```

The `.ocxproj` file tells OpenCircuitX:

- which language is used;
- which files belong to the project;
- which file is the simulation top level;
- how long the simulation should run.

**Open the project through `fsm_alu_ctrl.ocxproj`.** Do not open the
`.v` files on their own, because the project file defines the relationship
between the design and the testbench.

---

## Architecture of each file

### `fsm_alu_ctrl.v`

This file contains **two modules**:

1. `alu_param` — the same parameterizable ALU as in the ALU_PARAM
   example, included here so the FSM example is self-contained.
2. `fsm_alu_ctrl` — the FSM-controlled conditional accumulator, which
   instantiates the ALU.

#### The `alu_param` sub-module

```verilog
module alu_param #(
    parameter WIDTH = 4
)(
    input  wire [WIDTH-1:0] a,
    input  wire [WIDTH-1:0] b,
    input  wire [1:0]       op,
    output reg  [WIDTH-1:0] y,
    output reg              zero,
    output reg              carry,
    output reg              overflow,
    output wire             sign
);
    ...
endmodule
```

It is the same ALU used in the ALU_PARAM example: four operations
(`SUM`, `SUB`, `AND`, `OR`) selected by `op[1:0]`, with the four flags
`zero`, `carry`, `overflow`, `sign`. It is included in the same file so
that this example compiles without external dependencies.

#### The `fsm_alu_ctrl` module

```verilog
module fsm_alu_ctrl #(
    parameter WIDTH = 4
)(
    input  wire             clk,
    input  wire             rst,
    input  wire [WIDTH-1:0] din,
    output reg  [WIDTH-1:0] acc,
    output wire             busy
);
    localparam S_CHECK = 1'b0;
    localparam S_ADD   = 1'b1;

    reg state, next_state;

    reg  [1:0]       alu_op;
    wire [WIDTH-1:0] alu_y;
    wire             alu_zero, alu_carry, alu_overflow, alu_sign;

    alu_param #(.WIDTH(WIDTH)) ALU (
        .a        (acc),
        .b        (din),
        .op       (alu_op),
        .y        (alu_y),
        .zero     (alu_zero),
        .carry    (alu_carry),
        .overflow (alu_overflow),
        .sign     (alu_sign)
    );

    always @(posedge clk or posedge rst) begin
        if (rst) state <= S_CHECK;
        else     state <= next_state;
    end

    always @(*) begin
        alu_op     = 2'b01;
        next_state = state;
        case (state)
            S_CHECK: begin
                alu_op = 2'b01;
                if (alu_carry) next_state = S_ADD;
                else            next_state = S_CHECK;
            end
            S_ADD: begin
                alu_op     = 2'b00;
                next_state = S_CHECK;
            end
            default: next_state = S_CHECK;
        endcase
    end

    always @(posedge clk or posedge rst) begin
        if (rst)                 acc <= {WIDTH{1'b0}};
        else if (state == S_ADD) acc <= alu_y;
    end

    assign busy = (state == S_ADD);
endmodule
```

Key points:

- **Two states**: `S_CHECK` (evaluate the condition) and `S_ADD` (perform
  the addition). Only **one bit** of state is needed.
- **ALU instance**: the ALU is a sub-module, connected to the
  accumulator (`acc`) and the input (`din`). Its `op` is controlled by
  `alu_op` (a `reg` computed in the combinational block).
- **`carry` is used as "borrow"**: in `S_CHECK`, the ALU is set to SUB
  (`2'b01`). The `carry` output of a SUB is the **borrow**: it is `1`
  when `a < b` (unsigned). So `alu_carry == 1` means `acc < din`.
- **The FSM reads the flag** in the combinational block:
  `if (alu_carry) next_state = S_ADD; else next_state = S_CHECK;`.
  This is the "control unit" pattern: the FSM's next state depends on a
  datapath flag.
- **`acc` update**: in a separate `always @(posedge clk)` block, `acc`
  is updated to `alu_y` only when `state == S_ADD`. In `S_CHECK`, `acc`
  is unchanged.
- **`busy`**: a combinational output that is `1` when the FSM is in
  `S_ADD`. It tells the outside world "the addition is being performed
  in this cycle".

### `tb_fsm_alu_ctrl.v`

This is the testbench. It has no ports and is not intended to be
synthesized. Its purpose is to generate stimulus and record waveforms.

It contains:

1. **Clock generator**:
   ```verilog
   always #5 clk = ~clk;
   ```
   Period 10 ns (100 MHz).

2. **Initial values**: `clk = 0`, `rst = 1`, `din = 0`.

3. **Waveform dump**:
   ```verilog
   $dumpfile("tb_fsm_alu_ctrl.vcd");
   $dumpvars(0, tb_fsm_alu_ctrl);
   ```
   Required for the OpenCircuitX Waveform tab.

4. **Stimulus**: six `din` values, 20 ns each (total 132 ns). Each value
   is held long enough for the FSM to do both `S_CHECK` and `S_ADD` if
   the condition is met.

The testbench declares:

- `reg clk, rst;` for the control inputs.
- `reg [3:0] din;` for the 4-bit input.
- `wire [3:0] acc;` for the 4-bit accumulator.
- `wire busy;` for the status output.

The testbench instantiates the design as `DUT`:

```verilog
fsm_alu_ctrl #(.WIDTH(4)) DUT (
    .clk  (clk),
    .rst  (rst),
    .din  (din),
    .acc  (acc),
    .busy (busy)
);
```

The simulation ends at `$finish`, which occurs at 132 ns.

### `fsm_alu_ctrl.ocxproj`

This is an INI-style OpenCircuitX project file. The important fields
are:

```ini
[Language]
Primary=Verilog
VerilogStandard=2001

[Files]
Count=2
File0=fsm_alu_ctrl.v
File1=tb_fsm_alu_ctrl.v

[Simulation]
TopEntity=tb_fsm_alu_ctrl
RunTime=200ns
TimeResolution=1ns
```

Key points:

- `Primary=Verilog` selects the Verilog toolchain.
- `File0` is the design file (which contains both `alu_param` and
  `fsm_alu_ctrl`).
- `File1` is the testbench.
- `TopEntity=tb_fsm_alu_ctrl` tells OpenCircuitX to simulate the
  testbench, not the design module directly.
- `RunTime=200ns` is the maximum simulation time. The testbench calls
  `$finish` at 132 ns, so the effective end is driven by `$finish`.

### `README.md`

This file explains the example, the files, the expected result and the
execution procedure.

---

## How the FSM-controlled conditional accumulator works

The FSM has two states:

| State | Meaning | `alu_op` | What happens |
|---|---|---|---|
| `S_CHECK` | Evaluate `acc < din` | SUB (`2'b01`) | ALU computes `acc - din`. `carry` = borrow = `(acc < din)`. |
| `S_ADD` | Perform `acc + din` | SUM (`2'b00`) | ALU computes `acc + din`. At clock edge, `acc <= alu_y`. |

The transitions are:

```text
S_CHECK --(carry = 1)--> S_ADD
S_CHECK --(carry = 0)--> S_CHECK
S_ADD   ---------------> S_CHECK
```

In words:

- In `S_CHECK`, the FSM asks the ALU "is `acc < din`?". If the answer is
  yes (`carry = 1`, borrow), it goes to `S_ADD`. If the answer is no
  (`carry = 0`), it stays in `S_CHECK`.
- In `S_ADD`, the FSM asks the ALU for `acc + din`, and at the clock
  edge the accumulator is updated. Then the FSM goes back to `S_CHECK`.

The `busy` output is `1` while the FSM is in `S_ADD`, i.e. during the
cycle in which the addition is performed.

### Why a two-cycle sequence?

The FSM uses **two cycles** per update:

1. `S_CHECK`: evaluate the condition (combinational).
2. `S_ADD`: perform the addition and update `acc` at the end of the
   cycle.

This is the classic "compare then act" pattern. It is simple and easy to
reason about. A more advanced FSM could combine the two steps in a
single cycle using a combinational MUX on `acc` (for example,
`acc <= (acc < din) ? alu_y : acc`), but then the state machine would
disappear: that would be pure combinational logic, not an FSM. The point
of this example is to show the FSM reading a flag, so the two-step
sequence is the right choice.

### Why is `carry` used as "borrow"?

The `alu_param` sub-module has a single `carry` flag. In SUM mode it is
the **unsigned carry-out**; in SUB mode it is the **borrow**. This is a
design choice of the ALU (it saves one output port, and in most
processors the same flag `C` is used for both carry and borrow). The FSM
knows that, when the ALU is in SUB mode, `carry == 1` means
`a < b`, and uses that to decide the next state.

If you want a dedicated `borrow` flag (some designs prefer that for
clarity), you can modify `alu_param` to have separate `carry` and
`borrow` outputs. In this example, the single `carry` flag is enough.

---

## How to run the example in OpenCircuitX

1. Start OpenCircuitX.
2. Select **Open Project**.
3. Navigate to:
   ```text
   C:\verilog\FSM_ALU_CTRL\fsm_alu_ctrl.ocxproj
   ```
4. Open the project.
5. Open `tb_fsm_alu_ctrl.v` in the HDL Editor if it is not already
   active.
6. Press **F6** to run the simulation.

OpenCircuitX will:

- pass the project Verilog files to Icarus Verilog;
- compile the `alu_param` sub-module, the `fsm_alu_ctrl` module and
  the testbench;
- run the simulation with `vvp`;
- load the generated VCD waveform data;
- switch to the **Waveform** tab.

---

## Expected result

The simulation runs from 0 ns to 132 ns.

| Time (ns) | Event | `state` | `acc` | `busy` | `din` |
|---:|---|---|---:|---:|---:|
| 0 | `rst = 1` | `S_CHECK` | 0 | 0 | 0 |
| 5 | posedge (`rst = 1`) | `S_CHECK` | 0 | 0 | 0 |
| 12 | `rst = 0`, `din = 5` | `S_CHECK` | 0 | 0 | 5 |
| 15 | posedge: `0 < 5` → `carry = 1` | `S_ADD` | 0 | **1** | 5 |
| 25 | posedge: `acc <= 0 + 5` | `S_CHECK` | **5** | 0 | 5 |
| 32 | `din = 3` | `S_CHECK` | 5 | 0 | 3 |
| 35 | posedge: `5 < 3` → `carry = 0` | `S_CHECK` | 5 | 0 | 3 |
| 45 | posedge: `5 < 3` → `carry = 0` | `S_CHECK` | 5 | 0 | 3 |
| 52 | `din = 10` | `S_CHECK` | 5 | 0 | 10 |
| 55 | posedge: `5 < 10` → `carry = 1` | `S_ADD` | 5 | **1** | 10 |
| 65 | posedge: `acc <= 5 + 10` | `S_CHECK` | **15** | 0 | 10 |
| 72 | `din = 8` | `S_CHECK` | 15 | 0 | 8 |
| 75 | posedge: `15 < 8` → `carry = 0` | `S_CHECK` | 15 | 0 | 8 |
| 85 | posedge: `15 < 8` → `carry = 0` | `S_CHECK` | 15 | 0 | 8 |
| 92 | `din = 12` | `S_CHECK` | 15 | 0 | 12 |
| 95 | posedge: `15 < 12` → `carry = 0` | `S_CHECK` | 15 | 0 | 12 |
| 105 | posedge: `15 < 12` → `carry = 0` | `S_CHECK` | 15 | 0 | 12 |
| 112 | `din = 14` | `S_CHECK` | 15 | 0 | 14 |
| 115 | posedge: `15 < 14` → `carry = 0` | `S_CHECK` | 15 | 0 | 14 |
| 125 | posedge: `15 < 14` → `carry = 0` | `S_CHECK` | 15 | 0 | 14 |
| 132 | `$finish` | `S_CHECK` | 15 | 0 | 14 |

Key observations:

- **`acc` updates twice**: from 0 to 5 at t = 25 ns, and from 5 to 15 at
  t = 65 ns. In both cases, the condition `acc < din` was true.
- **`acc` does not update** when `acc >= din`:
  - `din = 3` when `acc = 5` (5 < 3 is false).
  - `din = 8` when `acc = 15` (15 < 8 is false).
  - `din = 12` when `acc = 15` (15 < 12 is false).
  - `din = 14` when `acc = 15` (15 < 14 is false).
- **`busy` pulses twice**: 15–25 ns and 55–65 ns, each of 10 ns. These
  are the two `S_ADD` cycles.
- **Saturation**: once `acc` reaches 15 (the maximum 4-bit value), the
  condition `acc < din` can never be true again (since `din <= 15`), so
  the FSM stays in `S_CHECK` forever. This is a feature of the design
  ("saturating accumulator"), not a bug.

In the Waveform tab, add or inspect these signals:

```text
clk
rst
din
acc
busy
```

A useful check is to compare `busy` with the `acc` transitions: `busy`
is high in the cycle **before** `acc` changes, because the update happens
at the clock edge at the end of `S_ADD`.

---

## Comparison with the previous examples

This example is the **combination** of two previous blocks:

- the **FSM** from `FSM_101` (two-always-block pattern, `localparam`
  states);
- the **ALU** from `ALU_PARAM` (`carry`, `zero`, `overflow`, `sign`
  flags).

The main new feature is that the **FSM reads an ALU flag** to decide the
next state. This is the control-unit pattern of a processor.

| Aspect | FSM_101 | ALU_PARAM | FSM_ALU_CTRL |
|---|---|---|---|
| Design file | `fsm_101.v` | `alu_param.v` | `fsm_alu_ctrl.v` |
| Modules in the file | 1 | 1 | **2** (`alu_param`, `fsm_alu_ctrl`) |
| Sub-module instantiation | no | no | **yes** (`alu_param`) |
| FSM states | 4 | none | **2** |
| ALU flags used | none | all | **`carry`** |
| Purpose of the FSM | detect "101" | none | **decide when to add** |
| Accumulator register | no | no | **yes** (`acc`) |
| Outputs | `dout` | `y`, flags | **`acc`, `busy`** |
| Stimulus | serial bits | buses | **bus values** |
| Duration | 170 ns | 260 ns | **132 ns** |

A useful exercise is to compare this example with a **combined
ALU + FSM + accumulator** design from the QSPICE examples (if you have
one): the Verilog version uses a clock and a testbench, whereas the
QSPICE version uses an external clock source and PWL stimulus, but the
logic is the same.

---

## Generated files

After pressing **F6**, Icarus Verilog creates:

```text
tb_fsm_alu_ctrl.vcd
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

### Compilation error: `alu_param` not found

Check that `fsm_alu_ctrl.v` contains **both** modules (`alu_param` and
`fsm_alu_ctrl`). The `fsm_alu_ctrl` module instantiates `alu_param`, so
the sub-module must be in the same file (or in another file listed in
the project, but in this example it is inside `fsm_alu_ctrl.v`).

### Compilation error: `alu_carry` not declared

Check that `alu_carry` is declared as a `wire` in `fsm_alu_ctrl`:

```verilog
wire alu_zero, alu_carry, alu_overflow, alu_sign;
```

It is connected to the `carry` port of the ALU instance:

```verilog
.carry (alu_carry),
```

If the wire is missing, the compiler will complain.

### `acc` does not update

Check that:

1. The condition `alu_carry` is being set in `S_CHECK`. In `S_CHECK`,
   `alu_op = 2'b01` (SUB), so `alu_carry` is the borrow
   `(acc < din)`.
2. The state actually transitions to `S_ADD` when `alu_carry == 1`.
3. The `acc` update happens in the `always @(posedge clk)` block when
   `state == S_ADD`.

A common mistake is to write `if (acc < din)` directly instead of using
the `alu_carry` flag; that would not demonstrate the "FSM reads ALU
flag" pattern.

### `busy` is always 0

Check that `busy` is assigned to `(state == S_ADD)`:

```verilog
assign busy = (state == S_ADD);
```

If `busy` is always 0, the FSM never enters `S_ADD`, which means
`alu_carry` is never 1, which means the condition `acc < din` is never
true. Verify the `din` values in the testbench.

### `busy` is always 1

Check the `case (state)` in the combinational block. If `S_ADD` is
missing or has the wrong `next_state`, the FSM could get stuck in
`S_ADD`. Ensure that `S_ADD` sets `next_state = S_CHECK`.

### The FSM stays in `S_CHECK` forever

This can happen if:

- `din` is always ≤ `acc` (e.g. `din = 0` and `acc = 0`).
- The `alu_op` in `S_CHECK` is not SUB (`2'b01`).
- The `alu_param` module has a bug in the SUB branch.

In the testbench, the sequence `din = 5, 3, 10, ...` is designed so that
at least two transitions to `S_ADD` occur (`acc = 0 < 5` and
`acc = 5 < 10`).

### The simulation ends at 132 ns, not 200 ns

That is expected. The testbench calls `$finish` after the six stimulus
slots (12 ns reset + 6 × 20 ns = 132 ns). The `RunTime=200ns` in the
project file is only the maximum allowed time; the effective end is
driven by `$finish`.

---

## Optional: command-line verification

If Icarus Verilog is available on your `PATH`, you can also verify the
example outside OpenCircuitX:

```bat
cd C:\verilog\FSM_ALU_CTRL
iverilog -g2012 -o fsm_alu_ctrl_sim.vvp fsm_alu_ctrl.v tb_fsm_alu_ctrl.v
vvp fsm_alu_ctrl_sim.vvp
```

This should produce `tb_fsm_alu_ctrl.vcd` in the same folder.

---

## Summary

This example demonstrates the complete Verilog simulation flow in
OpenCircuitX, and it is the first example that combines an **FSM** with
an **ALU**:

```text
fsm_alu_ctrl.v  +  tb_fsm_alu_ctrl.v
        │
        ▼
   Icarus Verilog
        │
        ▼
   tb_fsm_alu_ctrl.vcd
        │
        ▼
 OpenCircuitX Waveform tab
```

Expected result: the FSM uses the ALU's `carry` flag (borrow from a SUB
operation) to decide whether `acc < din`. When the condition is true,
the FSM moves to `S_ADD`, where the ALU performs `acc + din` and `acc`
is updated at the clock edge. The `busy` output pulses for one clock
cycle during each addition. The testbench exercises two successful
updates (`acc = 0 → 5` and `acc = 5 → 15`) and several no-op cycles
when `acc >= din`.