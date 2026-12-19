# OpenCircuitX Verilog Example: Full-Adder

## Overview

This is a minimal, complete OpenCircuitX example that demonstrates:

- writing a Verilog design module with **three inputs** and **two outputs**;
- using **internal wires** to build a circuit structurally;
- combining two half-adders and an OR gate;
- writing a Verilog testbench for Icarus Verilog;
- generating a VCD waveform file;
- running the simulation from OpenCircuitX with **F6**;
- inspecting the result in the **Waveform** tab.

The design is a **full-adder**, which adds three 1-bit inputs:

```text
sum  = a ^ b ^ cin
cout = (a & b) | (cin & (a ^ b))
```

- `a`, `b` and `cin` are the three inputs (two operand bits and a carry-in).
- `sum` is the sum bit (least significant bit of the addition).
- `cout` is the carry-out bit (most significant bit of the addition).

Unlike the half-adder, the full-adder has a carry-in input, which makes
it **chainable**: you can connect the `cout` of one full-adder to the
`cin` of the next to add multi-bit numbers. A chain of N full-adders
builds an N-bit ripple-carry adder.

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
FULL_ADDER\
├── full_adder.v          Design module
├── tb_full_adder.v       Testbench
├── full_adder.ocxproj    OpenCircuitX project file
└── README.md             This file
```

The `.ocxproj` file tells OpenCircuitX:

- which language is used;
- which files belong to the project;
- which file is the simulation top level;
- how long the simulation should run.

**Open the project through `full_adder.ocxproj`.** Do not open the `.v`
files on their own, because the project file defines the relationship
between the design and the testbench.

---

## Architecture of each file

### `full_adder.v`

This is the design under test.

It declares one module with **three inputs** and **two outputs**:

```verilog
module full_adder (
    input  wire a,
    input  wire b,
    input  wire cin,
    output wire sum,
    output wire cout
);
    wire s1;
    wire c1;
    wire c2;

    assign s1   = a ^ b;
    assign c1   = a & b;
    assign sum  = s1 ^ cin;
    assign c2   = s1 & cin;
    assign cout = c1 | c2;
endmodule
```

- `a`, `b` and `cin` are scalar inputs.
- `sum` and `cout` are scalar outputs.
- `s1`, `c1` and `c2` are **internal wires**. They are not ports of the
  module; they are simply intermediate signals used to make the structure
  explicit.

This example is **structural** rather than behavioral: instead of writing
`assign sum = a ^ b ^ cin;` and `assign cout = (a & b) | (b & cin) | (a & cin);`
directly, it breaks the circuit down into the same pieces a hardware
designer would use on paper:

1. **Half-adder 1 (HA1)**: computes the partial sum `s1 = a ^ b` and the
   carry `c1 = a & b`.
2. **Half-adder 2 (HA2)**: adds `cin` to `s1`, giving the final sum
   `sum = s1 ^ cin` and the second carry `c2 = s1 & cin`.
3. **OR gate**: combines the two carries, `cout = c1 | c2`.

The two forms are logically equivalent; this structural form is used
because it matches the classic textbook diagram of a full-adder and makes
the relation with the half-adder example obvious.

### `tb_full_adder.v`

This is the testbench. It has no ports and is not intended to be
synthesized. Its purpose is to generate stimulus and record waveforms.

It contains three `initial` blocks:

1. **Initial values**: sets `a = 0`, `b = 0`, `cin = 0`.
2. **Waveform dump**: requests a VCD file:
   ```verilog
   $dumpfile("tb_full_adder.vcd");
   $dumpvars(0, tb_full_adder);
   ```
   This is required for the OpenCircuitX Waveform tab to display signals
   when using Icarus Verilog.
3. **Stimulus**: walks through all **eight** input combinations:
   ```text
   000 for 20 ns
   001 for 20 ns
   010 for 20 ns
   011 for 20 ns
   100 for 20 ns
   101 for 20 ns
   110 for 20 ns
   111 for 20 ns
   ```

The testbench instantiates the design as `DUT`:

```verilog
full_adder DUT (
    .a(a),
    .b(b),
    .cin(cin),
    .sum(sum),
    .cout(cout)
);
```

The simulation ends at `$finish`, which occurs after 160 ns
(8 × 20 ns).

### `full_adder.ocxproj`

This is an INI-style OpenCircuitX project file. The important fields are:

```ini
[Language]
Primary=Verilog
VerilogStandard=2001

[Files]
Count=2
File0=full_adder.v
File1=tb_full_adder.v

[Simulation]
TopEntity=tb_full_adder
RunTime=200ns
TimeResolution=1ns
```

Key points:

- `Primary=Verilog` selects the Verilog toolchain.
- `File0` is the design file.
- `File1` is the testbench.
- `TopEntity=tb_full_adder` tells OpenCircuitX to simulate the testbench,
  not the design module directly.
- `RunTime=200ns` is the maximum simulation time. The testbench itself
  calls `$finish` at 160 ns, so the effective simulation ends there.
  `RunTime=200ns` leaves some margin beyond the 160 ns of stimulus.

### `README.md`

This file explains the example, the files, the expected result and the
execution procedure.

---

## How the full-adder works

The full-adder implements the truth table below:

| `a` | `b` | `cin` | `sum` | `cout` | Decimal |
|---:|---:|---:|---:|---:|---:|
| 0 | 0 | 0 | 0 | 0 | 0 |
| 0 | 0 | 1 | 1 | 0 | 1 |
| 0 | 1 | 0 | 1 | 0 | 1 |
| 0 | 1 | 1 | 0 | 1 | 2 |
| 1 | 0 | 0 | 1 | 0 | 1 |
| 1 | 0 | 1 | 0 | 1 | 2 |
| 1 | 1 | 0 | 0 | 1 | 2 |
| 1 | 1 | 1 | 1 | 1 | 3 |

The two outputs together represent the 2-bit binary result of
`a + b + cin`:

```text
{cout, sum} = a + b + cin
```

Examples:

- `0 + 0 + 0 = 0` → `cout = 0`, `sum = 0`
- `0 + 1 + 0 = 1` → `cout = 0`, `sum = 1`
- `1 + 1 + 0 = 2` → `cout = 1`, `sum = 0`
- `1 + 1 + 1 = 3` → `cout = 1`, `sum = 1`

### Relationship with the half-adder

The full-adder can be seen as **two half-adders plus an OR gate**:

```text
         a ─┐
            ├─ HA1 ─ s1 ─┐
         b ─┘            ├─ HA2 ─ sum
                     cin ─┘         │
                                     └─ c2 ─┐
              c1 ─────────────────────────  ├─ OR ─ cout
                                            ┘
```

The `full_adder.v` in this project implements exactly this structure with
the internal wires `s1`, `c1` and `c2`:

| Signal | Equation | Role |
|---|---|---|
| `s1` | `a ^ b` | Partial sum from HA1 |
| `c1` | `a & b` | Carry from HA1 |
| `sum` | `s1 ^ cin` | Final sum bit |
| `c2` | `s1 & cin` | Carry from HA2 |
| `cout` | `c1 \| c2` | Final carry-out |

You can verify this against the half-adder example:

- `s1` should look like the `sum` of the HALF_ADDER project.
- `c1` should look like the `carry` of the HALF_ADDER project.
- The final `sum` and `cout` are the result of adding `cin` to `s1`.

### Why the full-adder matters

A half-adder cannot be chained because it has no carry-in. The full-adder
solves this: its `cout` can be wired to the `cin` of the next stage. A
chain of N full-adders, with the `cin` of the first one tied to `0`,
computes the sum of two N-bit numbers. This is the **ripple-carry
adder**, the simplest multi-bit adder and the base of more advanced
structures such as the carry-lookahead adder.

---

## How to run the example in OpenCircuitX

1. Start OpenCircuitX.
2. Select **Open Project**.
3. Navigate to:
   ```text
   C:\verilog\FULL_ADDER\full_adder.ocxproj
   ```
4. Open the project.
5. Open `tb_full_adder.v` in the HDL Editor if it is not already active.
6. Press **F6** to run the simulation.

OpenCircuitX will:

- pass the project Verilog files to Icarus Verilog;
- compile the design and testbench;
- run the simulation with `vvp`;
- load the generated VCD waveform data;
- switch to the **Waveform** tab.

---

## Expected result

The simulation runs from 0 ns to 160 ns.

| Time interval | `a` | `b` | `cin` | `sum` | `cout` |
|---|---:|---:|---:|---:|---:|
| 0 ns – 20 ns | 0 | 0 | 0 | 0 | 0 |
| 20 ns – 40 ns | 0 | 0 | 1 | **1** | 0 |
| 40 ns – 60 ns | 0 | 1 | 0 | **1** | 0 |
| 60 ns – 80 ns | 0 | 1 | 1 | 0 | **1** |
| 80 ns – 100 ns | 1 | 0 | 0 | **1** | 0 |
| 100 ns – 120 ns | 1 | 0 | 1 | 0 | **1** |
| 120 ns – 140 ns | 1 | 1 | 0 | 0 | **1** |
| 140 ns – 160 ns | 1 | 1 | 1 | **1** | **1** |

Therefore:

- `sum` is high in the intervals `001`, `010`, `100` and `111`.
- `cout` is high in the intervals `011`, `101`, `110` and `111`.
- In the last interval (`111`), **both `sum` and `cout` are high**, because
  `1 + 1 + 1 = 3 = 11` in binary.
- `sum` and `cout` are never both high in any other interval.

This confirms that the full-adder is working correctly.

In the Waveform tab, add or inspect these signals:

```text
a
b
cin
sum
cout
```

A correct waveform should look like this:

```text
a     ____/----\____/----\____
b     ____/----\____/----\____
cin   __/----\____/----\____/--
sum   --/----\________/----\___
cout  ______/----\____/----\----
```

The exact drawing depends on the waveform viewer, but the important points
are:

- `sum` follows `a ^ b ^ cin`.
- `cout` follows the majority function: it is high when at least two of
  `a`, `b` and `cin` are high.
- In the last interval (`111`), both `sum` and `cout` are high, which is
  the only case where that happens.

---

## Comparison with the half-adder example

This example is intentionally parallel to the half-adder example. The main
differences are:

- **Three inputs instead of two**: `a`, `b`, `cin`.
- **Eight stimulus intervals instead of four**: 2³ = 8.
- **The testbench declares three input regs and two output wires**:
  `reg a, b, cin; wire sum, cout;`.
- **The simulation lasts 160 ns instead of 80 ns**: 8 × 20 ns.
- **Internal wires** in the design: `s1`, `c1`, `c2`.
- **The design is structural**: two half-adders plus an OR gate.

| Aspect | HALF_ADDER | FULL_ADDER |
|---|---|---|
| Design file | `half_adder.v` | `full_adder.v` |
| Inputs | 2 (`a`, `b`) | **3** (`a`, `b`, `cin`) |
| Outputs | 2 (`sum`, `carry`) | 2 (`sum`, `cout`) |
| Internal wires | none | **3** (`s1`, `c1`, `c2`) |
| Internal gates | 2 (XOR + AND) | **4** (2 XOR + 2 AND + 1 OR) |
| Stimulus intervals | 4 | **8** |
| Simulation length | 80 ns | **160 ns** |
| `RunTime` | 100 ns | **200 ns** |
| Handles carry-in | no | **yes** |
| Chainable | no | **yes** |

A useful exercise is to compare the full-adder waveform with the
half-adder example:

- The interval `cin = 0` of the full-adder (`000`, `010`, `100`, `110`)
  should show `sum` and `cout` behaving exactly like the half-adder with
  inputs `a` and `b`.
- The interval `cin = 1` shows the additional contribution of the
  carry-in.

---

## Generated files

After pressing **F6**, Icarus Verilog creates:

```text
tb_full_adder.vcd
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
   $dumpfile("tb_full_adder.vcd");
   $dumpvars(0, tb_full_adder);
   ```
2. The simulation actually ran to completion.
3. The file `tb_full_adder.vcd` exists in the project folder.
4. `tb_full_adder` is set as the simulation top level in the project file.

### The simulation stops immediately

Make sure the project is opened through `full_adder.ocxproj`, not by
opening only `full_adder.v`. The project file sets
`TopEntity=tb_full_adder`, which is required for the testbench to run.

### Only some outputs appear in the waveform viewer

Make sure you have added all the signals of interest to the waveform view:
`a`, `b`, `cin`, `sum` and `cout`. OpenCircuitX does not automatically
plot all signals; you need to add them manually.

### `sum` or `cout` are swapped

Check the port connections in the testbench:

```verilog
full_adder DUT (
    .a(a),
    .b(b),
    .cin(cin),
    .sum(sum),
    .cout(cout)
);
```

If `sum` and `cout` are connected in the wrong order, the waveforms will
not match the truth table.

### `sum` and `cout` are never both high

In a full-adder, `sum` and `cout` should **both be high** in the last
interval (`111`), because `1 + 1 + 1 = 3`, which in binary is `11`.
If that case does not show both high, check the equations in
`full_adder.v`.

### `cout` is high in the wrong intervals

The carry-out of a full-adder is the **majority function** of its three
inputs: it is high when **at least two** inputs are high. So `cout` should
be high in `011`, `101`, `110` and `111`. If it is high elsewhere, check
the equations in `full_adder.v`.

A common mistake is to write:

```verilog
assign cout = c1 | c2;
```

but connect `c2 = a & cin` (forgetting the `s1`). The correct form is:

```verilog
assign c2 = s1 & cin;
```

### `sum` looks like XOR of only two inputs

Check that the final sum uses the **partial sum `s1`**, not `a` or `b`
directly:

```verilog
assign sum = s1 ^ cin;
```

A common mistake is to write:

```verilog
assign sum = a ^ b;   // wrong: missing cin
```

### The simulation ends at 160 ns, not 200 ns

That is expected. The testbench calls `$finish` after the eight stimulus
intervals (8 × 20 ns = 160 ns). The `RunTime=200ns` in the project file
is only the maximum allowed time; the effective end is driven by
`$finish`.

---

## Optional: command-line verification

If Icarus Verilog is available on your `PATH`, you can also verify the
example outside OpenCircuitX:

```bat
cd C:\verilog\FULL_ADDER
iverilog -g2012 -o full_adder_sim.vvp full_adder.v tb_full_adder.v
vvp full_adder_sim.vvp
```

This should produce `tb_full_adder.vcd` in the same folder.

---

## Summary

This example demonstrates the complete Verilog simulation flow in
OpenCircuitX, and it is the first example that is **chainable**:

```text
full_adder.v  +  tb_full_adder.v
        │
        ▼
   Icarus Verilog
        │
        ▼
   tb_full_adder.vcd
        │
        ▼
 OpenCircuitX Waveform tab
```

Expected result: `{cout, sum}` is the 2-bit binary sum of `a`, `b` and
`cin`. The two outputs are both high only when all three inputs are high
(`1 + 1 + 1 = 11₂`).