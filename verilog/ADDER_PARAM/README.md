# OpenCircuitX Verilog Example: Parameterizable N-Bit Adder

## Overview

This is a complete OpenCircuitX example that demonstrates:

- using the **`parameter`** construct to make a module width-independent;
- overriding parameters at instantiation with `#(.WIDTH(n))`;
- instantiating the **same module twice** with different widths in the
  same testbench;
- using Verilog's **context-determined width** rule so that
  `{cout, sum} = a + b + cin` works for any `WIDTH`;
- writing a Verilog testbench for Icarus Verilog;
- generating a VCD waveform file;
- running the simulation from OpenCircuitX with **F6**;
- inspecting the result in the **Waveform** tab.

The design is a **parameterizable N-bit adder**:

```text
{cout, sum} = a + b + cin
```

The width is controlled by a `parameter`:

```verilog
module adder_param #(
    parameter WIDTH = 8
)(
    input  wire [WIDTH-1:0] a,
    input  wire [WIDTH-1:0] b,
    input  wire             cin,
    output wire [WIDTH-1:0] sum,
    output wire             cout
);
    assign {cout, sum} = a + b + cin;
endmodule
```

This single module replaces the structural 4-bit adder from the
ADDER_4BITS project and works for any width: 4, 8, 16, 32, 64, ...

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
ADDER_PARAM\
├── adder_param.v          Design module (parameterizable)
├── tb_adder_param.v       Testbench (two instances: 4-bit and 8-bit)
├── adder_param.ocxproj    OpenCircuitX project file
└── README.md              This file
```

The `.ocxproj` file tells OpenCircuitX:

- which language is used;
- which files belong to the project;
- which file is the simulation top level;
- how long the simulation should run.

**Open the project through `adder_param.ocxproj`.** Do not open the `.v`
files on their own, because the project file defines the relationship
between the design and the testbench.

---

## Architecture of each file

### `adder_param.v`

This is the design under test. It is a **single module with a
parameter**:

```verilog
module adder_param #(
    parameter WIDTH = 8
)(
    input  wire [WIDTH-1:0] a,
    input  wire [WIDTH-1:0] b,
    input  wire             cin,
    output wire [WIDTH-1:0] sum,
    output wire             cout
);
    assign {cout, sum} = a + b + cin;
endmodule
```

Key points:

- **`parameter WIDTH = 8`**: declares a parameter named `WIDTH` with a
  default value of 8. The value can be overridden at instantiation time.
- **`#( ... )`** after the module name: the parameter port list. In
  Verilog-2001, `parameter` declarations can be moved inside `#( ... )`
  in the module header, which is the style used here.
- **`[WIDTH-1:0]`**: the range of a bus whose width is `WIDTH`. When
  `WIDTH = 4`, this is `[3:0]`; when `WIDTH = 8`, this is `[7:0]`.
- **`assign {cout, sum} = a + b + cin;`**: the arithmetic addition,
  assigned to the concatenation of `cout` (1 bit) and `sum` (`WIDTH`
  bits). The result is a `WIDTH+1`-bit value, which holds the full sum
  including the carry-out.

#### Why `{cout, sum} = a + b + cin;` works for any `WIDTH`

Verilog arithmetic operators have **context-determined width**: the
width at which an expression is evaluated is the maximum of the widths
of the operands and the width of the target. In this case:

- `a` and `b` are `WIDTH` bits.
- `cin` is 1 bit.
- `{cout, sum}` is `WIDTH+1` bits.
- Therefore, the entire expression `a + b + cin` is evaluated at
  `WIDTH+1` bits, and the carry-out is not lost.

This is a standard Verilog idiom. If the target were `WIDTH` bits (for
example, `assign sum = a + b + cin;`), the carry would be lost because
the expression would be evaluated at `WIDTH` bits only. The
concatenation with `cout` is what forces the evaluation at `WIDTH+1`
bits.

#### Why a parameter instead of a fixed width?

With a fixed width, changing the adder from 4 bits to 8 bits means
copying the module, renaming it (e.g. `adder_4bits` vs `adder_8bits`)
and editing the ranges in every port and internal signal. With a
parameter, the same module works at any width. This is the standard way
to build **reusable hardware blocks** in Verilog.

Parameters are also used for:

- **Data path width** (32/64-bit ALUs, address generators, etc.);
- **Depth of memories** (number of entries in a FIFO or RAM);
- **Pipeline depth** (number of register stages);
- **Feature flags** (enable/disable optional functionality at
  compile time, so unused logic is not synthesized).

### `tb_adder_param.v`

This is the testbench. It has no ports and is not intended to be
synthesized. Its purpose is to generate stimulus and record waveforms
for **two instances of the same module**.

It instantiates the design twice, with different parameter values:

```verilog
adder_param #(.WIDTH(4)) UUT4 (
    .a(a4), .b(b4), .cin(cin4),
    .sum(sum4), .cout(cout4)
);

adder_param #(.WIDTH(8)) UUT8 (
    .a(a8), .b(b8), .cin(cin8),
    .sum(sum8), .cout(cout8)
);
```

Key points:

- **`#(.WIDTH(4))`**: the parameter override syntax. It sets
  `WIDTH = 4` for this instance, so `UUT4` is a 4-bit adder.
- **`#(.WIDTH(8))`**: sets `WIDTH = 8` for this instance, so `UUT8` is
  an 8-bit adder.
- Both instances use the **same module definition**. The parameters
  customize each instance at elaboration time.
- Each instance has its own ports and signals. `a4` is 4 bits wide,
  `a8` is 8 bits wide. Verilog checks that the port widths match the
  parameter values at compile time; a mismatch is an error.

The testbench declares:

- `reg [3:0] a4, b4; reg cin4;` — inputs for the 4-bit instance.
- `wire [3:0] sum4; wire cout4;` — outputs for the 4-bit instance.
- `reg [7:0] a8, b8; reg cin8;` — inputs for the 8-bit instance.
- `wire [7:0] sum8; wire cout8;` — outputs for the 8-bit instance.

The testbench applies **seven stimulus slots**, each held for 20 ns
(total 140 ns). Both adders are driven in parallel, so the same
simulation shows both widths:

| Slot | 4-bit stimulus | 4-bit result | 8-bit stimulus | 8-bit result |
|---:|---|---|---|---|
| 0 | 0 + 0 + 0 | `{cout4, sum4} = 00` | 0 + 0 + 0 | `{cout8, sum8} = 000` |
| 1 | 1 + 2 + 0 | 3 | 100 + 50 + 0 | 150 |
| 2 | 7 + 8 + 0 | 15 | 200 + 55 + 0 | 255 |
| 3 | 15 + 1 + 0 | 16 (overflow) | 255 + 1 + 0 | 256 (overflow) |
| 4 | 15 + 15 + 0 | 30 | 255 + 255 + 0 | 510 |
| 5 | 15 + 15 + 1 | 31 (max) | 255 + 255 + 1 | 511 (max) |
| 6 | 0 + 0 + 1 | 1 | 0 + 0 + 1 | 1 |

The two adders are stimulated with values that are proportional in
their respective ranges: `15` is the max 4-bit value and `255` is the
max 8-bit value; `31` is the max 5-bit result and `511` is the max
9-bit result, and so on. This makes the comparison between the two
widths intuitive.

### `adder_param.ocxproj`

This is an INI-style OpenCircuitX project file. The important fields
are:

```ini
[Language]
Primary=Verilog
VerilogStandard=2001

[Files]
Count=2
File0=adder_param.v
File1=tb_adder_param.v

[Simulation]
TopEntity=tb_adder_param
RunTime=200ns
TimeResolution=1ns
```

Key points:

- `Primary=Verilog` selects the Verilog toolchain.
- `File0` is the design file.
- `File1` is the testbench.
- `TopEntity=tb_adder_param` tells OpenCircuitX to simulate the
  testbench, not the design module directly.
- `RunTime=200ns` is the maximum simulation time. The testbench calls
  `$finish` at 140 ns, so the effective end is driven by `$finish`.

### `README.md`

This file explains the example, the files, the expected result and the
execution procedure.

---

## How the parameterized adder works

The adder computes the binary sum of two N-bit numbers plus a carry-in:

```text
{cout, sum[N-1:0]} = a[N-1:0] + b[N-1:0] + cin
```

The `(N+1)`-bit result `{cout, sum}` can represent values from `0` to
`2^(N+1) - 1`. For the two instances in the testbench:

| Instance | `WIDTH` | Max sum | Result range |
|---|---:|---:|---|
| `UUT4` | 4 | 31 (`15 + 15 + 1`) | 0 – 31 |
| `UUT8` | 8 | 511 (`255 + 255 + 1`) | 0 – 511 |

### The `{cout, sum}` idiom

The line:

```verilog
assign {cout, sum} = a + b + cin;
```

is the idiomatic Verilog way to compute a sum with carry-out. It relies
on **context-determined width** (see the discussion in the
`adder_param.v` section above). The same idiom appears in the
ADDER_4BITS example, where `WIDTH` was fixed at 4. Here it is
generalized to any `WIDTH` thanks to the parameter.

### Structural vs. behavioral

The ADDER_4BITS example was written **structurally**: four full-adders
instantiated in a `generate` loop, with an explicit internal carry chain
`c[4:0]`. That version is more faithful to a gate-level schematic but
much more verbose.

The `adder_param` example is written **behaviorally**: a single
`assign` line describes the arithmetic, and Verilog's synthesis tool
takes care of the internal structure. This is the more common style in
modern RTL design: describe what the circuit does, not how it is built.

Both forms are valid and produce equivalent hardware. The behavioral
form is preferred for new designs because it is shorter, easier to
maintain, and easier to parameterize. The structural form is useful for
understanding the internal mechanism or when a specific cell-level
structure is required (for example, a carry-save adder or a
carry-lookahead adder).

---

## How to run the example in OpenCircuitX

1. Start OpenCircuitX.
2. Select **Open Project**.
3. Navigate to:
   ```text
   C:\verilog\ADDER_PARAM\adder_param.ocxproj
   ```
4. Open the project.
5. Open `tb_adder_param.v` in the HDL Editor if it is not already
   active.
6. Press **F6** to run the simulation.

OpenCircuitX will:

- pass the project Verilog files to Icarus Verilog;
- compile the parameterized module and both instances (`UUT4`, `UUT8`);
- run the simulation with `vvp`;
- load the generated VCD waveform data;
- switch to the **Waveform** tab.

---

## Expected result

The simulation runs from 0 ns to 140 ns.

### 4-bit instance (`UUT4`)

| Time interval | `a4` | `b4` | `cin4` | `sum4` (dec) | `cout4` | `{cout4,sum4}` (dec) |
|---|---:|---:|---:|---:|---:|---:|
| 0 ns – 20 ns | 0 | 0 | 0 | 0 | 0 | 0 |
| 20 ns – 40 ns | 1 | 2 | 0 | 3 | 0 | 3 |
| 40 ns – 60 ns | 7 | 8 | 0 | 15 | 0 | 15 |
| 60 ns – 80 ns | 15 | 1 | 0 | 0 | **1** | 16 |
| 80 ns – 100 ns | 15 | 15 | 0 | 14 | **1** | 30 |
| 100 ns – 120 ns | 15 | 15 | 1 | 15 | **1** | 31 |
| 120 ns – 140 ns | 0 | 0 | 1 | 1 | 0 | 1 |

### 8-bit instance (`UUT8`)

| Time interval | `a8` | `b8` | `cin8` | `sum8` (dec) | `cout8` | `{cout8,sum8}` (dec) |
|---|---:|---:|---:|---:|---:|---:|
| 0 ns – 20 ns | 0 | 0 | 0 | 0 | 0 | 0 |
| 20 ns – 40 ns | 100 | 50 | 0 | 150 | 0 | 150 |
| 40 ns – 60 ns | 200 | 55 | 0 | 255 | 0 | 255 |
| 60 ns – 80 ns | 255 | 1 | 0 | 0 | **1** | 256 |
| 80 ns – 100 ns | 255 | 255 | 0 | 254 | **1** | 510 |
| 100 ns – 120 ns | 255 | 255 | 1 | 255 | **1** | 511 |
| 120 ns – 140 ns | 0 | 0 | 1 | 1 | 0 | 1 |

Therefore:

- Both adders compute the **same operation** at their respective widths.
- In slots 3, 4 and 5, both adders overflow (`cout = 1`), because the
  sum exceeds the maximum unsigned value of the width. This is the
  expected behavior: the carry-out is set, and `sum` holds the low
  `WIDTH` bits of the result.
- In slot 6, `cin = 1` with zero operands produces a sum of 1, which is
  the "add 1" case.

This confirms that the parameterized adder is working correctly at both
widths.

In the Waveform tab, add or inspect these signals:

```text
a4   b4   cin4   sum4   cout4
a8   b8   cin8   sum8   cout8
```

The two groups of signals correspond to the two instances. A useful
visual check is:

- `cout4` should be high in slots 3, 4 and 5 (60–120 ns).
- `cout8` should be high in slots 3, 4 and 5 (60–120 ns) as well,
  because the overflow pattern of the 8-bit instance mirrors that of
  the 4-bit instance.
- `sum4` and `sum8` follow the "Decimal" column in the tables above.

---

## Comparison with the previous examples

This example is a **generalization** of the ADDER_4BITS project. The
main differences are:

- **`parameter`** instead of fixed ranges: `WIDTH-1:0` adapts to any
  width.
- **Two instances** of the same module with different `WIDTH` values.
- **Behavioral style**: a single `assign {cout, sum} = a + b + cin;`
  instead of the structural `generate` loop.
- **Parameter override syntax**: `#(.WIDTH(4))` and `#(.WIDTH(8))`.

| Aspect | ADDER_4BITS | ADDER_PARAM |
|---|---|---|
| Design file | `adder_4bits.v` | `adder_param.v` |
| Fixed width | 4 bits | **Any width** (`parameter WIDTH`) |
| Modules in the file | 2 (`full_adder`, `adder_4bits`) | **1** (`adder_param`) |
| Style | Structural (`generate` loop) | **Behavioral** (`assign`) |
| Instances in testbench | 1 | **2** (`UUT4`, `UUT8`) |
| Parameter override | None | **`#(.WIDTH(n))`** |
| Test cases | 10 | **7** (both instances in parallel) |
| Stimulus duration | 200 ns | **140 ns** |
| `RunTime` | 250 ns | **200 ns** |

A useful exercise is to compare the `UUT4` waveform of this example
with the ADDER_4BITS example:

- For the same `a`, `b`, `cin` values, the `sum` and `cout` should be
  identical in both examples, even though the internal implementation
  is completely different (structural vs. behavioral).
- This confirms that the behavioral `assign {cout, sum} = a + b + cin;`
  produces the same hardware as the four-full-adder chain.

---

## Generated files

After pressing **F6**, Icarus Verilog creates:

```text
tb_adder_param.vcd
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
module adder_param #(
    parameter WIDTH = 8
)( ... );
```

A common mistake is to declare `parameter` inside the module body
instead of in the `#(...)` list. Both are valid in Verilog-2001, but the
`#(...)` form is the standard way for parameters that configure the
module from outside.

### Compilation error: port width mismatch

When you override `WIDTH`, the widths of the ports change accordingly.
You must connect them to signals of the right width:

```verilog
adder_param #(.WIDTH(4)) UUT4 (
    .a(a4),   // a4 must be [3:0]
    ...
);
```

If you connect a 4-bit signal to an 8-bit port (or vice versa), Verilog
will emit a width-mismatch warning or error.

### The 4-bit instance overflows in slot 3, but the 8-bit instance does not

That is expected. In slot 3, the 4-bit instance computes `15 + 1 = 16`,
which exceeds the 4-bit maximum (15) and sets `cout4 = 1`. The 8-bit
instance computes `255 + 1 = 256`, which is well within the 8-bit range
(max 255), so `cout8 = 0`.

If you want both to overflow simultaneously, use the same relative
overflow condition: `max + 1`. For the 4-bit adder, that is `15 + 1`;
for the 8-bit adder, that is `255 + 1`. That is exactly what slot 3
does.

### The 8-bit sum looks wrong compared to the 4-bit sum

Remember that `sum8` is the low 8 bits of the sum, and `cout8` is the
9th bit. For example, in slot 4, `255 + 255 = 510`, which in binary is
`111111110`. The 8-bit low part is `11111110` (254) and the carry-out
is `1`. If you read `sum8` alone, you get 254; if you read
`{cout8, sum8}`, you get 510. Both are correct.

### The parameter `WIDTH` is ignored

Check the instantiation syntax. It must use `#(.WIDTH(4))` (with the
parameter name) and not just `#(4)` (positional). The positional form
works if `WIDTH` is the only parameter, but the named form is clearer
and more robust if more parameters are added later:

```verilog
adder_param #(.WIDTH(4)) UUT4 ( ... );   // named: correct
adder_param #(4)         UUT4 ( ... );   // positional: also works here
```

### `{cout, sum} = a + b + cin;` loses the carry

Check that the target is `{cout, sum}` (WIDTH+1 bits) and not just
`sum` (WIDTH bits):

```verilog
assign {cout, sum} = a + b + cin;   // correct
assign sum          = a + b + cin;   // WRONG: carry is lost
```

The concatenation with `cout` is what forces Verilog to evaluate the
addition at WIDTH+1 bits. Without it, the sum is truncated to WIDTH
bits and the carry-out is discarded.

### The simulation ends at 140 ns, not 200 ns

That is expected. The testbench calls `$finish` after the seven stimulus
slots (7 × 20 ns = 140 ns). The `RunTime=200ns` in the project file is
only the maximum allowed time; the effective end is driven by `$finish`.

---

## Optional: command-line verification

If Icarus Verilog is available on your `PATH`, you can also verify the
example outside OpenCircuitX:

```bat
cd C:\verilog\ADDER_PARAM
iverilog -g2012 -o adder_param_sim.vvp adder_param.v tb_adder_param.v
vvp adder_param_sim.vvp
```

This should produce `tb_adder_param.vcd` in the same folder.

---

## Summary

This example demonstrates the complete Verilog simulation flow in
OpenCircuitX, and it is the first example that uses **`parameter`** to
make a module width-independent and **instantiates the same module
twice** with different widths:

```text
adder_param.v  +  tb_adder_param.v
        │
        ▼
   Icarus Verilog
        │
        ▼
   tb_adder_param.vcd
        │
        ▼
 OpenCircuitX Waveform tab
```

Expected result: both `UUT4` (4-bit) and `UUT8` (8-bit) compute
`{cout, sum} = a + b + cin` correctly. The carry-out is set whenever
the sum exceeds the maximum unsigned value of the width. The same
module definition produces both instances, demonstrating the power of
the `parameter` construct.