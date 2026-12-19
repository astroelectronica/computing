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
└── ACCUMULATOR/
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

### Sequential blocks

| # | Folder | Module | Inputs | Outputs | Function | Test slot | Duration |
|---:|---|---|---|---|---|---|---|
| 12 | `COUNTER_4BITS` | `counter_4bits` | `clk`, `rst`, `en` | `q[3:0]` | 4-bit up counter, async reset | 10 ns | ≈320 ns |
| 13 | `ACCUMULATOR` | `accumulator` | `clk`, `rst`, `en`, `din[W-1:0]` | `acc[W-1:0]` | `acc <= acc + din` | 10 ns | 140 ns |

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
| 12 | `COUNTER_4BITS` | **`always @(posedge clk)`**, **clock generator in testbench** | Sequential logic, async reset, synchronous enable, wrap-around |
| 13 | `ACCUMULATOR` | **`{WIDTH{1'b0}}`** (replication), **`always @(posedge clk or posedge rst)`** | Register + arithmetic, `acc <= acc + din`, truncation |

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

### Phase 2 — Functional blocks (8–11)

Move from single gates to **blocks with more than one output** and
**multi-bit buses**. Learn the difference between scalar and vector
ports, the `generate` construct, and how to make a module
width-independent with `parameter`.

Examples: `HALF_ADDER` → `FULL_ADDER` → `ADDER_4BITS` → `ADDER_PARAM`.

### Phase 3 — Sequential logic (12–13)

Introduce the clock, the asynchronous reset and the synchronous enable.
At the end of this phase you should be able to:

- write an `always @(posedge clk or posedge rst)` block;
- generate a clock in a testbench with `always #5 clk = ~clk;`;
- distinguish combinational from sequential logic;
- combine a register with arithmetic (`acc <= acc + din`).

Examples: `COUNTER_4BITS` → `ACCUMULATOR`.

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
| 4-bit up counter | `COUNTER_4BITS` | ✅ Complete, verified |
| Parameterizable N-bit accumulator | `ACCUMULATOR` | ✅ Complete, verified |

---

## Possible next examples

The following blocks are natural extensions of the current set and
would be added following the same four-file pattern:

- **Parametrizable up/down counter** (introduces `up_down` input and
  conditional increment/decrement).
- **Parametrizable ALU** (introduces `case` and a `localparam` for
  opcodes).
- **Finite state machine** (introduces the two-`always`-block pattern
  and `localparam` for states).
- **Sequential multiplier** (shift-and-add, uses the accumulator as a
  building block).
- **Register file** (introduces `reg [W-1:0] mem [0:D-1]`, indexed
  access).
- **FIFO** (introduces pointers, full/empty flags).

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
