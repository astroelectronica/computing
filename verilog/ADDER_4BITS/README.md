# OpenCircuitX Verilog Example: 4-Bit Ripple-Carry Adder

## Overview

This is a complete OpenCircuitX example that demonstrates:

- writing a Verilog design module with **multi-bit buses**;
- using the **`generate`** construct to instantiate a chain of full-adders;
- **multiple modules in one file** (`full_adder` and `adder_4bits`);
- writing a Verilog testbench for Icarus Verilog with representative
  test cases;
- generating a VCD waveform file;
- running the simulation from OpenCircuitX with **F6**;
- inspecting the result in the **Waveform** tab.

The design is a **4-bit ripple-carry adder**:

```text
{cout, sum[3:0]} = a[3:0] + b[3:0] + cin
```

- `a[3:0]` and `b[3:0]` are the two 4-bit operands.
- `cin` is the carry-in bit (from a previous stage).
- `sum[3:0]` is the 4-bit sum.
- `cout` is the carry-out bit (to the next stage).

A 4-bit adder can compute sums from `0` (`0 + 0 + 0`) up to `31`
(`15 + 15 + 1`), which needs 5 bits to represent: `{cout, sum}`.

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
ADDER_4BITS\
├── adder_4bits.v          Design module (two modules inside)
├── tb_adder_4bits.v       Testbench
├── adder_4bits.ocxproj    OpenCircuitX project file
└── README.md              This file
```

The `.ocxproj` file tells OpenCircuitX:

- which language is used;
- which files belong to the project;
- which file is the simulation top level;
- how long the simulation should run.

**Open the project through `adder_4bits.ocxproj`.** Do not open the `.v`
files on their own, because the project file defines the relationship
between the design and the testbench.

---

## Architecture of each file

### `adder_4bits.v`

This file contains **two modules**:

1. `full_adder` — a 1-bit full-adder (the same logic as the FULL_ADDER
   project, but written in a compact behavioral form).
2. `adder_4bits` — the 4-bit ripple-carry adder, built from four
   `full_adder` instances.

Both modules live in the same file because the 4-bit adder needs the
1-bit full-adder. In Verilog, this is the usual way to keep a design and
its sub-module together when they are tightly coupled.

#### The `full_adder` sub-module

```verilog
module full_adder (
    input  wire a,
    input  wire b,
    input  wire cin,
    output wire sum,
    output wire cout
);
    assign sum  = a ^ b ^ cin;
    assign cout = (a & b) | (cin & (a ^ b));
endmodule
```

This is a compact behavioral version of the full-adder from the
FULL_ADDER project. It computes:

- `sum` = `a XOR b XOR cin`
- `cout` = majority of `a`, `b`, `cin` = `(a & b) | (cin & (a ^ b))`

#### The `adder_4bits` module

```verilog
module adder_4bits (
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       cin,
    output wire [3:0] sum,
    output wire       cout
);
    wire [4:0] c;
    assign c[0] = cin;

    genvar i;
    generate
        for (i = 0; i < 4; i = i + 1) begin : g_fa
            full_adder fa (
                .a    (a[i]),
                .b    (b[i]),
                .cin  (c[i]),
                .sum  (sum[i]),
                .cout (c[i+1])
            );
        end
    endgenerate

    assign cout = c[4];
endmodule
```

Key points:

- **Bus ports**: `[3:0]` declares a 4-bit vector, `[4:0]` a 5-bit vector.
  The `wire [4:0] c` is the internal carry chain.
- **`genvar i`** declares the loop variable for `generate`.
- **`generate ... for ... begin : g_fa ... end endgenerate`** instantiates
  four `full_adder` modules, one per bit. The label `g_fa` gives the
  generate block a name, which is required by Verilog for hierarchy
  purposes.
- **`a[i]`, `b[i]`, `sum[i]`, `c[i]`, `c[i+1]`** use **bit-select** on
  vectors: the `i`-th bit of a bus.
- The **carry chain** is: `cin` → `c[1]` → `c[2]` → `c[3]` → `cout`.
  Each full-adder's `cout` feeds the next full-adder's `cin`.
- `assign cout = c[4]` exposes the final carry as the module output.

#### Why "ripple-carry"?

Because the carry "ripples" from bit 0 to bit 3 through the chain: bit 0
must finish its addition before bit 1 can see the correct `cin`, and so
on. This makes the circuit simple but relatively slow: the delay grows
linearly with the number of bits. Faster variants (carry-lookahead,
carry-select) compute the carries in parallel at the cost of more logic.

#### Behavioral alternative

For comparison, the same 4-bit adder can be written in one line as:

```verilog
assign {cout, sum} = a + b + cin;
```

This is the idiomatic Verilog way: the addition produces a 5-bit result
whose MSB is the carry-out. The structural version (with `generate`) was
chosen for this example because it makes the ripple-carry structure
explicit and reuses the full-adder module from the previous project.

### `tb_adder_4bits.v`

This is the testbench. It has no ports and is not intended to be
synthesized. Its purpose is to generate stimulus and record waveforms.

It contains three `initial` blocks:

1. **Initial values**: sets `a = 0`, `b = 0`, `cin = 0`.
2. **Waveform dump**: requests a VCD file:
   ```verilog
   $dumpfile("tb_adder_4bits.vcd");
   $dumpvars(0, tb_adder_4bits);
   ```
   This is required for the OpenCircuitX Waveform tab to display signals
   when using Icarus Verilog.
3. **Stimulus**: walks through **ten representative test cases**,
   each held for 20 ns.

The testbench declares:

- `reg [3:0] a; reg [3:0] b;` — two 4-bit input buses.
- `reg cin;` — 1-bit carry-in.
- `wire [3:0] sum;` — 4-bit output bus.
- `wire cout;` — 1-bit carry-out.

The testbench instantiates the design as `DUT`:

```verilog
adder_4bits DUT (
    .a(a),
    .b(b),
    .cin(cin),
    .sum(sum),
    .cout(cout)
);
```

The simulation ends at `$finish`, which occurs after 200 ns
(10 × 20 ns).

#### Why not test all 512 combinations?

The 4-bit adder has 9 input bits (`a[3:0]`, `b[3:0]`, `cin`), so an
exhaustive test would need `2^9 = 512` combinations. At 20 ns each, that
would be 10 µs of simulated time. For this example we test **ten
representative cases** that cover the design space:

- the minimum sum (`0 + 0 + 0`);
- a basic non-trivial sum (`1 + 2 + 0`);
- the maximum sum without overflow (`7 + 8 + 0`);
- several distinct operand pairs that give the same sum (`10 + 5` and
  `12 + 3`, both 15);
- the smallest overflow (`15 + 1 + 0 = 16`);
- the maximum without carry-in (`15 + 15 + 0 = 30`);
- the carry-in alone (`0 + 0 + 1`);
- an overflow with carry-in (`7 + 8 + 1 = 16`);
- the absolute maximum (`15 + 15 + 1 = 31`).

This is a common strategy in verification: **exhaustive for small
designs, representative for larger ones**. For a real 32-bit adder, you
would use randomized testing or formal verification.

### `adder_4bits.ocxproj`

This is an INI-style OpenCircuitX project file. The important fields are:

```ini
[Language]
Primary=Verilog
VerilogStandard=2001

[Files]
Count=2
File0=adder_4bits.v
File1=tb_adder_4bits.v

[Simulation]
TopEntity=tb_adder_4bits
RunTime=250ns
TimeResolution=1ns
```

Key points:

- `Primary=Verilog` selects the Verilog toolchain.
- `File0` is the design file (with both modules inside).
- `File1` is the testbench.
- `TopEntity=tb_adder_4bits` tells OpenCircuitX to simulate the testbench,
  not the design module directly.
- `RunTime=250ns` is the maximum simulation time. The testbench itself
  calls `$finish` at 200 ns, so the effective simulation ends there.
  `RunTime=250ns` leaves some margin beyond the 200 ns of stimulus.

### `README.md`

This file explains the example, the files, the expected result and the
execution procedure.

---

## How the 4-bit adder works

The 4-bit adder computes the binary sum of two 4-bit numbers plus a
carry-in:

```text
{cout, sum} = a + b + cin
```

The 5-bit result `{cout, sum}` can represent values from `0` to `31`.
Examples:

- `0 + 0 + 0 = 0` → `cout = 0`, `sum = 0` (`00000`)
- `7 + 8 + 0 = 15` → `cout = 0`, `sum = 15` (`01111`)
- `15 + 1 + 0 = 16` → `cout = 1`, `sum = 0` (`10000`)
- `15 + 15 + 1 = 31` → `cout = 1`, `sum = 15` (`11111`)

### The ripple-carry mechanism

The adder is built from four full-adders, one per bit. Each full-adder
receives the two operand bits at its position and the carry from the
previous stage:

```text
cin ──► FA0 ──► c[1] ──► FA1 ──► c[2] ──► FA2 ──► c[3] ──► FA3 ──► cout
        ▲              ▲              ▲              ▲
        │              │              │              │
      a[0],b[0]      a[1],b[1]      a[2],b[2]      a[3],b[3]
```

Bit 0 (FA0) computes the least significant bit of the sum (`sum[0]`) and
its carry (`c[1]`). That carry becomes the input of bit 1 (FA1), and so
on, until bit 3 (FA3) produces `sum[3]` and the final `cout`.

The "ripple" is the propagation of the carry from one full-adder to the
next. Bit 3 cannot produce its final sum until the carry from bit 2 has
propagated all the way from bit 0. In the worst case (`15 + 1 = 16`), the
carry travels through all four stages.

---

## How to run the example in OpenCircuitX

1. Start OpenCircuitX.
2. Select **Open Project**.
3. Navigate to:
   ```text
   C:\verilog\ADDER_4BITS\adder_4bits.ocxproj
   ```
4. Open the project.
5. Open `tb_adder_4bits.v` in the HDL Editor if it is not already active.
6. Press **F6** to run the simulation.

OpenCircuitX will:

- pass the project Verilog files to Icarus Verilog;
- compile the two modules (`full_adder` and `adder_4bits`) and the
  testbench;
- run the simulation with `vvp`;
- load the generated VCD waveform data;
- switch to the **Waveform** tab.

---

## Expected result

The simulation runs from 0 ns to 200 ns.

| Time interval | `a` | `b` | `cin` | Expected `sum` | Expected `cout` | Decimal |
|---|---:|---:|---:|---:|---:|---:|
| 0 ns – 20 ns | 0 | 0 | 0 | 0 | 0 | 0 |
| 20 ns – 40 ns | 1 | 2 | 0 | 3 | 0 | 3 |
| 40 ns – 60 ns | 7 | 8 | 0 | 15 | 0 | 15 |
| 60 ns – 80 ns | 10 | 5 | 0 | 15 | 0 | 15 |
| 80 ns – 100 ns | 12 | 3 | 0 | 15 | 0 | 15 |
| 100 ns – 120 ns | 15 | 1 | 0 | 0 | **1** | 16 |
| 120 ns – 140 ns | 15 | 15 | 0 | 14 | **1** | 30 |
| 140 ns – 160 ns | 0 | 0 | 1 | 1 | 0 | 1 |
| 160 ns – 180 ns | 7 | 8 | 1 | 0 | **1** | 16 |
| 180 ns – 200 ns | 15 | 15 | 1 | 15 | **1** | 31 |

Therefore:

- `cout` is low for the first five intervals (results ≤ 15) and the
  eighth interval (`0 + 0 + 1 = 1`).
- `cout` is high when the sum is ≥ 16: intervals 6, 7, 9 and 10.
- `sum` takes various values: 0, 3, 15, 15, 15, 0, 14, 1, 0, 15.
- In intervals 6, 7, 9 and 10, `cout = 1` and `sum` is the low 4 bits of
  the result:
  - `15 + 1 = 16` → `sum = 0` (`16 - 16`)
  - `15 + 15 = 30` → `sum = 14` (`30 - 16`)
  - `7 + 8 + 1 = 16` → `sum = 0` (`16 - 16`)
  - `15 + 15 + 1 = 31` → `sum = 15` (`31 - 16`)

This confirms that the 4-bit adder is working correctly.

In the Waveform tab, add or inspect these signals:

```text
a
b
cin
sum
cout
```

Because `a`, `b` and `sum` are buses of 4 bits, the waveform viewer will
show them either as a 4-bit value or expanded into individual bits
(`a[0]`, `a[1]`, ...). The exact display depends on the viewer settings.
The key point is that `{cout, sum}` represents the decimal value in the
"Decimal" column of the table above.

---

## Comparison with the previous examples

This example is the first with **multi-bit buses** and the first that
**instantiates another module**. The main differences are:

- **Bus ports**: `[3:0]` instead of scalar `a`, `b`, `y`.
- **Multiple modules in one file**: `full_adder` and `adder_4bits`.
- **`generate` construct**: to instantiate four full-adders.
- **Internal carry chain**: `wire [4:0] c`.
- **Representative (not exhaustive) testing**: 10 cases instead of all
  512.
- **Longer simulation**: 200 ns instead of 160 ns.

| Aspect | HALF_ADDER | FULL_ADDER | ADDER_4BITS |
|---|---|---|---|
| Design file | `half_adder.v` | `full_adder.v` | `adder_4bits.v` |
| Modules in the file | 1 | 1 | **2** (`full_adder`, `adder_4bits`) |
| Inputs | 2 scalar | 3 scalar | **2 buses (4 bits) + 1 scalar** |
| Outputs | 2 scalar | 2 scalar | **1 bus (4 bits) + 1 scalar** |
| Internal wires | 0 | 3 | **5** (`c[4:0]`) |
| Uses `generate` | no | no | **yes** |
| Internal gates | 2 (XOR + AND) | 4 | **20** (4 × 4 full-adder + 4 OR) |
| Test cases | 4 | 8 | **10 representative** |
| Stimulus duration | 80 ns | 160 ns | **200 ns** |
| `RunTime` | 100 ns | 200 ns | **250 ns** |

A useful exercise is to compare the 4-bit adder with the full-adder
example:

- The 4-bit adder is exactly **four full-adders chained**.
- If you set `a[3:1] = 0` and `b[3:1] = 0` in the testbench, the outputs
  `sum[0]` and `cout` should behave like the full-adder with inputs
  `a[0]`, `b[0]`, `cin`.

---

## Generated files

After pressing **F6**, Icarus Verilog creates:

```text
tb_adder_4bits.vcd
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

### Compilation error: `full_adder` not found

Check that `adder_4bits.v` contains **both** modules (`full_adder` and
`adder_4bits`). The 4-bit adder instantiates `full_adder`, so the
sub-module must be in the same file (or in another file listed in the
project, but in this example it is inside `adder_4bits.v`).

### Compilation error: `generate` syntax error

Check that the `genvar` is declared **outside** the `generate` block,
and that the `for` loop is inside `generate ... endgenerate`:

```verilog
genvar i;
generate
    for (i = 0; i < 4; i = i + 1) begin : g_fa
        full_adder fa ( ... );
    end
endgenerate
```

A common mistake is to declare `genvar` inside the loop header.

### The Waveform tab is empty

Check the following:

1. The testbench contains:
   ```verilog
   $dumpfile("tb_adder_4bits.vcd");
   $dumpvars(0, tb_adder_4bits);
   ```
2. The simulation actually ran to completion.
3. The file `tb_adder_4bits.vcd` exists in the project folder.
4. `tb_adder_4bits` is set as the simulation top level in the project file.

### The simulation stops immediately

Make sure the project is opened through `adder_4bits.ocxproj`, not by
opening only `adder_4bits.v`. The project file sets
`TopEntity=tb_adder_4bits`, which is required for the testbench to run.

### `sum` and `cout` do not match the table

Check the case ordering. The testbench applies the ten cases in the
order shown in the expected-result table. If you have edited the
testbench, make sure the `a`, `b` and `cin` values and the `#20`
intervals are correctly aligned.

### `cout` is high but `sum` looks wrong

Remember that `cout` is the high bit of a 5-bit result: `{cout, sum}`.
For example, in the last interval (`15 + 15 + 1 = 31`):

- `cout = 1` (the 16's bit)
- `sum = 15` (the low 4 bits: `15 = 1111`)

If you read `sum` as a 4-bit unsigned number, you get 15. If you read
`{cout, sum}` as a 5-bit unsigned number, you get 31. Both are correct.

### `cout` is always low

Check that the carry chain `c` is correctly wired:

```verilog
assign c[0] = cin;
...
.cin  (c[i]),
.cout (c[i+1])
...
assign cout = c[4];
```

A common mistake is to leave `c[0]` unassigned or to assign `cout`
directly to `c[3]` instead of `c[4]`.

### `cout` is always high

Check that `c[0]` is assigned to `cin` (not to `1'b1` or left
unassigned). If `c[0]` is `1'b1`, the carry-in is stuck at 1 and the
adder will overflow more often than expected.

### The simulation ends at 200 ns, not 250 ns

That is expected. The testbench calls `$finish` after the ten stimulus
intervals (10 × 20 ns = 200 ns). The `RunTime=250ns` in the project file
is only the maximum allowed time; the effective end is driven by
`$finish`.

---

## Optional: command-line verification

If Icarus Verilog is available on your `PATH`, you can also verify the
example outside OpenCircuitX:

```bat
cd C:\verilog\ADDER_4BITS
iverilog -g2012 -o adder_4bits_sim.vvp adder_4bits.v tb_adder_4bits.v
vvp adder_4bits_sim.vvp
```

This should produce `tb_adder_4bits.vcd` in the same folder.

---

## Summary

This example demonstrates the complete Verilog simulation flow in
OpenCircuitX, and it is the first **multi-bit** design that **reuses a
module** via `generate`:

```text
adder_4bits.v  +  tb_adder_4bits.v
        │
        ▼
   Icarus Verilog
        │
        ▼
   tb_adder_4bits.vcd
        │
        ▼
 OpenCircuitX Waveform tab
```

Expected result: `{cout, sum[3:0]}` is the 5-bit binary sum of
`a[3:0]`, `b[3:0]` and `cin`. The result ranges from 0 (`0 + 0 + 0`) to
31 (`15 + 15 + 1`).