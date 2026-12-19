# OpenCircuitX Verilog Example: Half-Adder

## Overview

This is a minimal, complete OpenCircuitX example that demonstrates:

- writing a Verilog design module with **two outputs**;
- combining two basic gates (XOR and AND) into a functional block;
- writing a Verilog testbench for Icarus Verilog;
- generating a VCD waveform file;
- running the simulation from OpenCircuitX with **F6**;
- inspecting the result in the **Waveform** tab.

The design is a **half-adder**, which adds two 1-bit inputs:

```text
sum   = a ^ b
carry = a & b
```

- `sum` is the sum bit (least significant bit of the addition).
- `carry` is the carry-out bit (most significant bit of the addition).

A half-adder is called "half" because it can only add two bits without
considering a carry-in from a previous stage. Two half-adders plus an OR
gate form a **full-adder**, which can be chained to add multi-bit numbers.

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
HALF_ADDER\
├── half_adder.v          Design module
├── tb_half_adder.v       Testbench
├── half_adder.ocxproj    OpenCircuitX project file
└── README.md             This file
```

The `.ocxproj` file tells OpenCircuitX:

- which language is used;
- which files belong to the project;
- which file is the simulation top level;
- how long the simulation should run.

**Open the project through `half_adder.ocxproj`.** Do not open the `.v`
files on their own, because the project file defines the relationship
between the design and the testbench.

---

## Architecture of each file

### `half_adder.v`

This is the design under test.

It declares one module with two inputs and **two outputs**:

```verilog
module half_adder (
    input  wire a,
    input  wire b,
    output wire sum,
    output wire carry
);
    assign sum   = a ^ b;
    assign carry = a & b;
endmodule
```

- `a` and `b` are scalar inputs.
- `sum` and `carry` are scalar outputs.
- `assign sum = a ^ b;` uses a XOR gate.
- `assign carry = a & b;` uses an AND gate.
- There is no clock and no state. Both outputs depend only on the current
  values of the inputs.

This is the **first example with more than one output**. In Verilog, a
module can declare as many outputs as needed, and each output can be
driven by its own continuous assignment (or inside an `always` block).

The two assignments are independent and order does not matter. Each one
implements one gate of the half-adder:

- XOR produces the `sum` bit.
- AND produces the `carry` bit.

### `tb_half_adder.v`

This is the testbench. It has no ports and is not intended to be
synthesized. Its purpose is to generate stimulus and record waveforms.

It contains three `initial` blocks:

1. **Initial values**: sets `a = 0` and `b = 0`.
2. **Waveform dump**: requests a VCD file:
   ```verilog
   $dumpfile("tb_half_adder.vcd");
   $dumpvars(0, tb_half_adder);
   ```
   This is required for the OpenCircuitX Waveform tab to display signals
   when using Icarus Verilog.
3. **Stimulus**: walks through the four input combinations:
   ```text
   00 for 20 ns
   01 for 20 ns
   10 for 20 ns
   11 for 20 ns
   ```

The testbench instantiates the design as `DUT` with **two output wires**:

```verilog
half_adder DUT (
    .a(a),
    .b(b),
    .sum(sum),
    .carry(carry)
);
```

The simulation ends at `$finish`, which occurs after 80 ns.

### `half_adder.ocxproj`

This is an INI-style OpenCircuitX project file. The important fields are:

```ini
[Language]
Primary=Verilog
VerilogStandard=2001

[Files]
Count=2
File0=half_adder.v
File1=tb_half_adder.v

[Simulation]
TopEntity=tb_half_adder
RunTime=100ns
TimeResolution=1ns
```

Key points:

- `Primary=Verilog` selects the Verilog toolchain.
- `File0` is the design file.
- `File1` is the testbench.
- `TopEntity=tb_half_adder` tells OpenCircuitX to simulate the testbench,
  not the design module directly.
- `RunTime=100ns` is the maximum simulation time. The testbench itself
  calls `$finish` at 80 ns, so the effective simulation ends there.

### `README.md`

This file explains the example, the files, the expected result and the
execution procedure.

---

## How the half-adder works

The half-adder implements the truth table below:

| `a` | `b` | `sum` | `carry` | Decimal |
|---:|---:|---:|---:|---:|
| 0 | 0 | 0 | 0 | 0 |
| 0 | 1 | 1 | 0 | 1 |
| 1 | 0 | 1 | 0 | 1 |
| 1 | 1 | 0 | 1 | 2 |

The half-adder computes the binary addition of `a` and `b`:

- `sum` is the result bit of `a + b` (modulo 2): `a XOR b`.
- `carry` is the carry-out bit: `a AND b`.

The two outputs together represent the 2-bit result `{carry, sum}`:

- `00 + 00 = 00` (decimal 0)
- `00 + 01 = 01` (decimal 1)
- `01 + 00 = 01` (decimal 1)
- `01 + 01 = 10` (decimal 2)

The last case (`11`) is the key one: `1 + 1 = 2`, which in binary is
`10` — the sum bit is `0` and the carry bit is `1`.

### Why "half" adder?

A half-adder has no carry-in input. It can add two single bits, but it
cannot be chained to add multi-bit numbers because there is no way to
pass the carry from one bit position to the next.

A **full-adder** solves this problem by adding three bits: `a`, `b` and
a carry-in `cin`. It produces `sum` and a carry-out `cout`. A full-adder
can be built from two half-adders and an OR gate:

```text
          a ─┐
             ├─ HA1 ─ sum1 ─┐
          b ─┘              ├─ HA2 ─ sum
                        cin ─┘         │
                                        └─ OR ─ cout
```

This is why the half-adder is the natural first step: it introduces the
two core operations of binary addition (XOR for sum, AND for carry) before
combining them into the full-adder.

---

## How to run the example in OpenCircuitX

1. Start OpenCircuitX.
2. Select **Open Project**.
3. Navigate to:
   ```text
   C:\verilog\HALF_ADDER\half_adder.ocxproj
   ```
4. Open the project.
5. Open `tb_half_adder.v` in the HDL Editor if it is not already active.
6. Press **F6** to run the simulation.

OpenCircuitX will:

- pass the project Verilog files to Icarus Verilog;
- compile the design and testbench;
- run the simulation with `vvp`;
- load the generated VCD waveform data;
- switch to the **Waveform** tab.

---

## Expected result

The simulation runs from 0 ns to 80 ns.

| Time interval | `a` | `b` | Expected `sum` | Expected `carry` |
|---|---:|---:|---:|---:|
| 0 ns – 20 ns | 0 | 0 | 0 | 0 |
| 20 ns – 40 ns | 0 | 1 | **1** | 0 |
| 40 ns – 60 ns | 1 | 0 | **1** | 0 |
| 60 ns – 80 ns | 1 | 1 | 0 | **1** |

Therefore:

- `sum` is low during the first 20 ns and the last 20 ns.
- `sum` is high during the middle 40 ns (intervals `01` and `10`).
- `carry` is low during the first 60 ns.
- `carry` is high during the last 20 ns (interval `11`).
- The two outputs are **never high at the same time** in this testbench.

This confirms that the half-adder is working correctly.

In the Waveform tab, add or inspect these signals:

```text
a
b
sum
carry
```

A correct waveform should look like this:

```text
a      ____/----\____
b      ____/----\____
sum    __/----\______
carry  __________/----
```

The exact drawing depends on the waveform viewer, but the important points
are:

- `sum` follows `a ^ b` (the same waveform as the XOR example).
- `carry` follows `a & b` (the same waveform as the AND example).
- `sum` and `carry` are the two halves of the 2-bit result.

---

## Comparison with the basic-gate examples

This example is intentionally parallel to the basic-gate examples, so
that all of them can be used together as a short lab on combinational
logic. The main differences are:

- **Two outputs instead of one**: `sum` and `carry`.
- **The design combines two gates**: XOR and AND.
- **The testbench declares two output wires**: `wire sum; wire carry;`.
- **The README documents two expected waveforms**.

| Aspect | AND | OR | NAND | NOR | XOR | EXOR | XNOR | NOT | HALF_ADDER |
|---|---|---|---|---|---|---|---|---|---|
| Design file | `and_gate.v` | `or_gate.v` | `nand_gate.v` | `nor_gate.v` | `xor_gate.v` | `exor_gate.v` | `xnor_gate.v` | `not_gate.v` | `half_adder.v` |
| Inputs | 2 | 2 | 2 | 2 | 2 | 2 | 2 | 1 | 2 |
| Outputs | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | **2** |
| Internal gates | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | **2** |
| Operator | `&` | `|` | `~(a & b)` | `~(a | b)` | `^` | `^` | `~(a ^ b)` | `~a` | `^` and `&` |
| Output high when | both inputs are 1 | at least one input is 1 | at least one input is 0 | both inputs are 0 | inputs are different | inputs are different | inputs are equal | input is 0 | sum: inputs differ; carry: both inputs are 1 |
| Output high for | last 20 ns | last 60 ns | first 60 ns | first 20 ns | middle 40 ns | middle 40 ns | first 20 ns + last 20 ns | first 20 ns | sum: middle 40 ns; carry: last 20 ns |

A useful exercise is to compare the half-adder waveform with the XOR and
AND examples:

- `sum` should be **identical** to the `y` of the XOR example.
- `carry` should be **identical** to the `y` of the AND example.

If you open the VCD files of the XOR and AND examples and the half-adder
in the same viewer, you can verify this visually.

---

## Generated files

After pressing **F6**, Icarus Verilog creates:

```text
tb_half_adder.vcd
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
   $dumpfile("tb_half_adder.vcd");
   $dumpvars(0, tb_half_adder);
   ```
2. The simulation actually ran to completion.
3. The file `tb_half_adder.vcd` exists in the project folder.
4. `tb_half_adder` is set as the simulation top level in the project file.

### The simulation stops immediately

Make sure the project is opened through `half_adder.ocxproj`, not by
opening only `half_adder.v`. The project file sets
`TopEntity=tb_half_adder`, which is required for the testbench to run.

### Only one output appears in the waveform viewer

Make sure you have added both `sum` and `carry` to the waveform view.
OpenCircuitX does not automatically plot all signals; you need to add
them manually.

### `sum` and `carry` are swapped

Check the port connections in the testbench:

```verilog
half_adder DUT (
    .a(a),
    .b(b),
    .sum(sum),
    .carry(carry)
);
```

If `sum` and `carry` are connected in the wrong order, the waveform will
show the AND result on `sum` and the XOR result on `carry`.

### `sum` looks like AND instead of XOR

Check that `half_adder.v` contains:

```verilog
assign sum = a ^ b;
```

and not:

```verilog
assign sum = a & b;
```

A common mistake is to confuse the XOR operator (`^`) with AND (`&`).

### `carry` looks like XOR instead of AND

Check that `half_adder.v` contains:

```verilog
assign carry = a & b;
```

and not:

```verilog
assign carry = a ^ b;
```

### `sum` and `carry` are both high at the same time

In a half-adder, `sum` and `carry` should **never** both be high at the
same time for the truth table:

| `a` | `b` | `sum` | `carry` |
|---:|---:|---:|---:|
| 0 | 0 | 0 | 0 |
| 0 | 1 | 1 | 0 |
| 1 | 0 | 1 | 0 |
| 1 | 1 | 0 | 1 |

If you see both high at the same time, one of the two assignments is
wrong. The only case where `carry = 1` is `11`, and in that case `sum`
must be `0`.

### The simulation ends at 80 ns, not 100 ns

That is expected. The testbench calls `$finish` after the four stimulus
intervals (4 × 20 ns = 80 ns). The `RunTime=100ns` in the project file
is only the maximum allowed time; the effective end is driven by
`$finish`.

---

## Optional: command-line verification

If Icarus Verilog is available on your `PATH`, you can also verify the
example outside OpenCircuitX:

```bat
cd C:\verilog\HALF_ADDER
iverilog -g2012 -o half_adder_sim.vvp half_adder.v tb_half_adder.v
vvp half_adder_sim.vvp
```

This should produce `tb_half_adder.vcd` in the same folder.

---

## Summary

This example demonstrates the complete Verilog simulation flow in
OpenCircuitX, and it is the first example with **two outputs** and **two
internal gates**:

```text
half_adder.v  +  tb_half_adder.v
        │
        ▼
   Icarus Verilog
        │
        ▼
   tb_half_adder.vcd
        │
        ▼
 OpenCircuitX Waveform tab
```

Expected result: `sum` is high when `a` and `b` differ, and `carry` is
high when `a` and `b` are both high. This is the binary addition of two
1-bit numbers.