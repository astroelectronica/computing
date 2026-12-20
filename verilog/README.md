# Verilog Examples — OpenCircuitX + Icarus Verilog

A collection of self-contained Verilog examples designed to be opened,
simulated and inspected in **OpenCircuitX**, using **Icarus Verilog**
as the simulation back-end.

Each example is a complete, runnable mini-project with the same
four-file structure: a design module, a testbench, an `.ocxproj`
project file and a detailed `README.md`.

The goal of this repository is **learning by doing**: every example
introduces one or two new Verilog constructs and one new hardware
concept, building on top of the previous ones.

---

## Repository layout

```text
verilog/
├── AND/
├── OR/
├── NAND/
├── NOR/
├── XOR/
├── XNOR/
├── NOT/
├── HALF_ADDER/
├── FULL_ADDER/
├── ADDER_4BITS/
├── ADDER_PARAM/
├── COUNTER_4BITS/
├── ACCUMULATOR/
├── ALU_PARAM/
├── FSM_101/
├── FSM_ALU_CTRL/
└── SEQ_MULT/
```

Each folder contains exactly the same four files:

```text
<example>/
├── <name>.v           Design module
├── tb_<name>.v        Testbench
├── <name>.ocxproj     OpenCircuitX project file
└── README.md          Example documentation
```

---

## Tools

| Tool | Role | Source |
|---|---|---|
| **OpenCircuitX** | HDL editor, project manager, waveform viewer | [github.com/openlab-x/OpenCircuitX](https://github.com/openlab-x/OpenCircuitX) |
| **Icarus Verilog** | Verilog compiler and simulator | [iverilog.icarus.com](http://iverilog.icarus.com/) |
| **OSS CAD Suite** | Bundle with Icarus Verilog, Yosys, nextpnr, etc. | [github.com/YosysHQ/oss-cad-suite-build](https://github.com/YosysHQ/oss-cad-suite-build) |
| **QSPICE** | Mixed-signal circuit simulator (for Verilog integration) | [qspice.com](https://www.qspice.com/) |

`OpenCircuitX` does not ship Icarus Verilog by itself. You need to
install **OSS CAD Suite** (or Icarus Verilog separately) and point
OpenCircuitX to `iverilog.exe` and `vvp.exe` in **Tools > Settings**.

Typical OSS CAD Suite paths on Windows:

```text
C:\oss-cad-suite\bin\iverilog.exe
C:\oss-cad-suite\bin\vvp.exe
```

---

## How to run any example

1. Open **OpenCircuitX**.
2. **Open Project** → select the example's `.ocxproj` file, e.g.:
   ```text
   C:\verilog\AND\and_gate.ocxproj
   ```
3. Open the testbench (`tb_*.v`) in the **HDL Editor**.
4. Press **F6** to run the simulation.
5. In the **Waveform** tab, add the signals of interest
   (`a`, `b`, `y`, etc.).
6. Compare the waveform with the expected table in that example's
   `README.md`.

The `.ocxproj` file sets the testbench as the simulation top level
(`TopEntity=tb_*`). **Always open the project through the `.ocxproj`
file**, not by opening a `.v` file on its own.

---

## Master table

### Basic gates (combinational)

| # | Folder | Module | Inputs | Outputs | Function | Test slot | Duration |
|---:|---|---|---|---|---|---|---|
| 1 | `AND` | `and_gate` | `a`, `b` | `y` | `a & b` | 20 ns | 80 ns |
| 2 | `OR` | `or_gate` | `a`, `b` | `y` | `a \| b` | 20 ns | 80 ns |
| 3 | `NAND` | `nand_gate` | `a`, `b` | `y` | `~(a & b)` | 20 ns | 80 ns |
| 4 | `NOR` | `nor_gate` | `a`, `b` | `y` | `~(a \| b)` | 20 ns | 80 ns |
| 5 | `XOR` | `xor_gate` | `a`, `b` | `y` | `a ^ b` | 20 ns | 80 ns |
| 6 | `XNOR` | `xnor_gate` | `a`, `b` | `y` | `~(a ^ b)` | 20 ns | 80 ns |
| 7 | `NOT` | `not_gate` | `a` | `y` | `~a` | 20 ns | 40 ns |

> **Note on EXOR**: EXOR (Exclusive OR) is another name for XOR.
> Both terms refer to the same logic function. There is no separate
> `EXOR` folder because it would be a duplicate of `XOR`. The Verilog
> operator for both is `^`.

### Functional blocks (combinational)

| # | Folder | Module | Inputs | Outputs | Function | Test slot | Duration |
|---:|---|---|---|---|---|---|---|
| 8 | `HALF_ADDER` | `half_adder` | `a`, `b` | `sum`, `carry` | `a + b` (1 bit) | 20 ns | 80 ns |
| 9 | `FULL_ADDER` | `full_adder` | `a`, `b`, `cin` | `sum`, `cout` | `a + b + cin` (1 bit) | 20 ns | 160 ns |
| 10 | `ADDER_4BITS` | `adder_4bits` | `a[3:0]`, `b[3:0]`, `cin` | `sum[3:0]`, `cout` | 4-bit ripple-carry adder | 20 ns | 200 ns |
| 11 | `ADDER_PARAM` | `adder_param` | `a[W-1:0]`, `b[W-1:0]`, `cin` | `sum[W-1:0]`, `cout` | Parameterizable N-bit adder | 20 ns | 140 ns |
| 12 | `ALU_PARAM` | `alu_param` | `a[W-1:0]`, `b[W-1:0]`, `op[1:0]` | `y[W-1:0]`, `zero`, `carry`, `overflow`, `sign` | Parameterizable N-bit ALU (SUM, SUB, AND, OR) | 20 ns | 260 ns |

### Sequential blocks

| # | Folder | Module | Inputs | Outputs | Function | Test slot | Duration |
|---:|---|---|---|---|---|---|---|
| 13 | `COUNTER_4BITS` | `counter_4bits` | `clk`, `rst`, `en` | `q[3:0]` | 4-bit up counter, async reset | 10 ns | ≈320 ns |
| 14 | `ACCUMULATOR` | `accumulator` | `clk`, `rst`, `en`, `din[W-1:0]` | `acc[W-1:0]` | `acc <= acc + din` | 10 ns | 140 ns |

### FSM and control-unit examples

| # | Folder | Module | Inputs | Outputs | Function | Test slot | Duration |
|---:|---|---|---|---|---|---|---|
| 15 | `FSM_101` | `fsm_101` | `clk`, `rst`, `din` | `dout` | Moore FSM: detects "101" on serial input | 10 ns | 170 ns |
| 16 | `FSM_ALU_CTRL` | `fsm_alu_ctrl` | `clk`, `rst`, `din[W-1:0]` | `acc[W-1:0]`, `busy` | FSM reads ALU `carry` (borrow) to decide when to add | 10 ns | 132 ns |
| 17 | `SEQ_MULT` | `seq_mult` | `clk`, `rst`, `start`, `a_in[W-1:0]`, `b_in[W-1:0]` | `p_out[2W-1:0]`, `busy`, `done` | Sequential shift-and-add multiplier (control unit + datapath) | 10 ns | ≈310 ns |

---

## Concepts introduced per example

| # | Example | New Verilog construct | New hardware concept |
|---:|---|---|---|
| 1 | `AND` | `assign y = a & b;` | Combinational logic, truth table |
| 2 | `OR` | `assign y = a \| b;` | Logical duality of AND |
| 3 | `NAND` | `~(...)` operator | Universal gate, inverted output |
| 4 | `NOR` | `~(...)` operator | Universal gate, dual of NAND |
| 5 | `XOR` | `^` operator | Inequality detector, parity |
| 6 | `XNOR` | `~(a ^ b)` | Equality detector, complement of XOR |
| 7 | `NOT` | `~a` (single input) | Inverter, only 1-input gate |
| 8 | `HALF_ADDER` | **Two outputs** in one module | First functional block (XOR + AND) |
| 9 | `FULL_ADDER` | **Three inputs**, internal `wire` | Chainable adder, majority function |
| 10 | `ADDER_4BITS` | **Multi-bit buses**, **`generate`**, **`genvar`**, **two modules in one file** | Ripple-carry adder, bit-select, carry chain |
| 11 | `ADDER_PARAM` | **`parameter`**, **`#(.WIDTH(n))`**, **two instances of the same module** | Width-independent RTL |
| 12 | `ALU_PARAM` | **`always @(*)`, `case`, `localparam`** | Multi-operation ALU with flags (carry, overflow, zero, sign) |
| 13 | `COUNTER_4BITS` | **`always @(posedge clk)`**, **clock generator in testbench** | Sequential logic, async reset, synchronous enable, wrap-around |
| 14 | `ACCUMULATOR` | **`{WIDTH{1'b0}}`** (replication), **`always @(posedge clk or posedge rst)`** | Register + arithmetic, `acc <= acc + din`, truncation |
| 15 | `FSM_101` | **Two-always-block FSM pattern** | Moore FSM, state encoding with `localparam`, overlap handling |
| 16 | `FSM_ALU_CTRL` | **Sub-module instantiation** (`alu_param` inside `fsm_alu_ctrl`) | FSM reading datapath flags (control unit + datapath interaction) |
| 17 | `SEQ_MULT` | **`$clog2`**, event-based testbench (`@(posedge done)`), `$display` | Control unit + datapath architecture, shift-and-add algorithm, multi-cycle operation |

---

## Learning path

The examples are ordered so that each one builds on the previous ones.
The recommended order is:

### Phase 1 — Combinational basics (1–7)

Learn the `assign` statement, the basic operators (`&`, `|`, `~`, `^`)
and the truth tables of the two-input gates. At the end of this phase
you should be able to:

- write a module with two inputs and one output;
- write a testbench that walks through all four input combinations;
- read a waveform and check it against a truth table.

Examples: `AND`, `OR`, `NAND`, `NOR`, `XOR`, `XNOR`, `NOT`.

### Phase 2 — Functional blocks and buses (8–12)

Move from single gates to **blocks with more than one output**,
**multi-bit buses**, **`generate`** loops, **`parameter`** and
**`case`/`always @(*)`**.

Examples: `HALF_ADDER` → `FULL_ADDER` → `ADDER_4BITS` → `ADDER_PARAM`
→ `ALU_PARAM`.

### Phase 3 — Sequential logic (13–14)

Introduce the clock, the asynchronous reset and the synchronous enable.
Learn to write `always @(posedge clk)` blocks and generate clocks in
the testbench.

Examples: `COUNTER_4BITS` → `ACCUMULATOR`.

### Phase 4 — FSM and control (15–17)

Introduce the **finite state machine** (two-always-block pattern),
**state encoding with `localparam`**, **FSM reading datapath flags**,
and the **control unit + datapath architecture**.

Examples: `FSM_101` → `FSM_ALU_CTRL` → `SEQ_MULT`.

---

## The four-file pattern

Every example follows the same structure. Understanding this pattern
makes it easy to create new ones.

### 1. `<name>.v` — Design module

The synthesizable module. It declares its inputs and outputs and
implements the function. It has **no testbench logic** (no `$dumpfile`,
no `initial`, no `$finish`).

### 2. `tb_<name>.v` — Testbench

A module with no ports. It contains:

- a **clock generator** (`always #5 clk = ~clk;`) for sequential examples;
- **initial values** for all inputs;
- **`$dumpfile` and `$dumpvars`** — required for Icarus Verilog to
  produce the `.vcd` that OpenCircuitX uses for the Waveform tab;
- the **stimulus** sequence (walking through the truth table or the
  representative cases);
- a **`$finish`** to end the simulation.

### 3. `<name>.ocxproj` — OpenCircuitX project file

An INI file that tells OpenCircuitX:

- the language (`Primary=Verilog`);
- the list of files (`File0`, `File1`);
- the simulation top level (`TopEntity=tb_<name>`);
- the simulation time (`RunTime`).

### 4. `README.md` — Documentation

Explains the example: overview, requirements, architecture of each
file, how the circuit works, how to run it, expected result,
troubleshooting and optional command-line verification.

---

## Output files

When you press **F6**, Icarus Verilog creates a `.vcd` file in the
example folder:

```text
tb_<name>.vcd
```

That file is consumed by OpenCircuitX to populate the **Waveform** tab.
It is **generated automatically** and should not be committed to
version control.

---

## Integration with QSPICE (planned)

The Verilog modules in this repository are also intended to be used as
**O-Device** blocks inside **QSPICE** schematics. The general procedure
is:

1. Draw a hierarchical symbol in QSPICE and set its type to `Ø(.dll)`.
2. Add the same ports as the Verilog module (name, direction, data type).
3. Generate the C++ template with **Verilog Interface → Create C++ .DLL
   Main Template**.
4. Compile the Verilog to a DLL with **F5** (or **Compile Verilog to
   C++**).
5. Place the `.dll` next to the `.qsch` schematic and simulate with
   **`.tran`**.

A dedicated QSPICE example folder will be added to demonstrate this
integration for the `AND` gate and the `FSM_101` detector.

---

## Known limitations of OpenCircuitX

| Limitation | Impact | Workaround |
|---|---|---|
| **RTL View only parses VHDL** | The RTL View tab cannot draw a schematic for Verilog examples | Use an external flow (Yosys + `netlistsvg`) or write the equivalent in VHDL |
| **No integrated simulation tools** | Icarus Verilog and `vvp` must be installed separately | Install OSS CAD Suite and configure the paths in **Tools > Settings** |
| **No automatic waveform addition** | Signals must be added manually to the Waveform tab | Add `a`, `b`, `y`, etc. by clicking them in the schematic or selecting them in the viewer |
| **Project must be opened via `.ocxproj`** | Opening a `.v` file directly does not set the testbench as top level | Always use **File > Open Project** |

---

## External verification

If Icarus Verilog is on your `PATH`, you can verify any example from
the command line, without OpenCircuitX:

```bat
cd C:\verilog\<EXAMPLE>
iverilog -g2012 -o sim.vvp <name>.v tb_<name>.v
vvp sim.vvp
```

This produces the same `tb_<name>.vcd` file that OpenCircuitX would
generate.

---

## Status of the examples

| Example | Folder | Status |
|---|---|---|
| 2-input AND | `AND` | ✅ Complete, verified |
| 2-input OR | `OR` | ✅ Complete, verified |
| 2-input NAND | `NAND` | ✅ Complete, verified |
| 2-input NOR | `NOR` | ✅ Complete, verified |
| 2-input XOR | `XOR` | ✅ Complete, verified |
| 2-input XNOR | `XNOR` | ✅ Complete, verified |
| NOT (inverter) | `NOT` | ✅ Complete, verified |
| Half-adder | `HALF_ADDER` | ✅ Complete, verified |
| Full-adder | `FULL_ADDER` | ✅ Complete, verified |
| 4-bit ripple-carry adder | `ADDER_4BITS` | ✅ Complete, verified |
| Parameterizable N-bit adder | `ADDER_PARAM` | ✅ Complete, verified |
| Parameterizable N-bit ALU | `ALU_PARAM` | ✅ Complete, verified |
| 4-bit up counter | `COUNTER_4BITS` | ✅ Complete, verified |
| Parameterizable N-bit accumulator | `ACCUMULATOR` | ✅ Complete, verified |
| Moore FSM: "101" detector | `FSM_101` | ✅ Complete, verified |
| FSM + ALU conditional accumulator | `FSM_ALU_CTRL` | ✅ Complete, verified |
| Sequential multiplier (control + datapath) | `SEQ_MULT` | ✅ Complete, verified |

---

## Possible next examples

The following blocks are natural extensions of the current set and
would be added following the same four-file pattern:

- **Parametrizable up/down counter** (introduces `up_down` input and
  conditional increment/decrement).
- **Register file** (introduces `reg [W-1:0] mem [0:D-1]`, indexed
  access).
- **FIFO** (introduces pointers, full/empty flags).
- **Simple CPU** (control unit + datapath + register file + program
  counter).
- **Signed multiplier** (handles sign bit and product correction).

Each one would follow the same four-file structure and the same
`README.md` template.

---

## License

All examples are released under the MIT License.

---

## References

- [OpenCircuitX](https://github.com/openlab-x/OpenCircuitX)
- [Icarus Verilog](http://iverilog.icarus.com/)
- [OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build)
- [Yosys](https://yosyshq.net/yosys/)
- [netlistsvg](https://github.com/nturley/netlistsvg)
- [QSPICE](https://www.qspice.com/)
