# OpenCircuitX Verilog Example: Single-Input NOT Gate (Inverter)

## Overview

This is a minimal, complete OpenCircuitX example that demonstrates:

- writing a simple Verilog design module;
- writing a Verilog testbench for Icarus Verilog;
- generating a VCD waveform file;
- running the simulation from OpenCircuitX with **F6**;
- inspecting the result in the **Waveform** tab.

The design is a single-input NOT gate (also called an inverter):

```text
y = ~a
```

The output `y` is always the logical complement of the input `a`:

- when `a = 0`, `y = 1`;
- when `a = 1`, `y = 0`.

The NOT gate is the only basic gate with a single input. Its truth table
has only two rows.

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
NOT\
├── not_gate.v          Design module
├── tb_not_gate.v       Testbench
├── not_gate.ocxproj    OpenCircuitX project file
└── README.md           This file
```

The `.ocxproj` file tells OpenCircuitX:

- which language is used;
- which files belong to the project;
- which file is the simulation top level;
- how long the simulation should run.

**Open the project through `not_gate.ocxproj`.** Do not open the `.v` files
on their own, because the project file defines the relationship between
the design and the testbench.

---

## Architecture of each file

### `not_gate.v`

This is the design under test.

It declares one module with **one input** and one output:

```verilog
module not_gate (
    input  wire a,
    output wire y
);
    assign y = ~a;
endmodule
```

- `a` is a scalar input.
- `y` is a scalar output.
- `assign y = ~a;` describes purely combinational logic.
- There is no clock and no state. The output depends only on the current
  value of the input.

Because the module is combinational, the simulation result is easy to
interpret: `y` should be the opposite of `a` at every instant.

In Verilog, the `~` operator is bitwise NOT. Since `a` and `y` are
one-bit signals, bitwise NOT and logical NOT (`!`) produce the same
result here. The bitwise form is used because it scales naturally to
multi-bit vectors (for example, `~8'b0000_1111 = 8'b1111_0000`).

### `tb_not_gate.v`

This is the testbench. It has no ports and is not intended to be
synthesized. Its purpose is to generate stimulus and record waveforms.

It contains three `initial` blocks:

1. **Initial values**: sets `a = 0`.
2. **Waveform dump**: requests a VCD file:
   ```verilog
   $dumpfile("tb_not_gate.vcd");
   $dumpvars(0, tb_not_gate);
   ```
   This is required for the OpenCircuitX Waveform tab to display signals
   when using Icarus Verilog.
3. **Stimulus**: walks through the two input combinations:
   ```text
   0 for 20 ns
   1 for 20 ns
   ```

Unlike the two-input gate examples, the testbench here has **only one
input** (`a`), because the NOT gate has only one input. There is no `b`
signal.

The testbench instantiates the design as `DUT`:

```verilog
not_gate DUT (
    .a(a),
    .y(y)
);
```

The simulation ends at `$finish`, which occurs after 40 ns (two intervals
of 20 ns each).

### `not_gate.ocxproj`

This is an INI-style OpenCircuitX project file. The important fields are:

```ini
[Language]
Primary=Verilog
VerilogStandard=2001

[Files]
Count=2
File0=not_gate.v
File1=tb_not_gate.v

[Simulation]
TopEntity=tb_not_gate
RunTime=100ns
TimeResolution=1ns
```

Key points:

- `Primary=Verilog` selects the Verilog toolchain.
- `File0` is the design file.
- `File1` is the testbench.
- `TopEntity=tb_not_gate` tells OpenCircuitX to simulate the testbench,
  not the design module directly.
- `RunTime=100ns` is the maximum simulation time. The testbench itself
  calls `$finish` at 40 ns, so the effective simulation ends there.
  `RunTime=100ns` is intentionally larger than 40 ns to leave room for
  future extensions of the testbench.

### `README.md`

This file explains the example, the files, the expected result and the
execution procedure.

---

## How the NOT gate works

The NOT gate implements the truth table below:

| `a` | `y` |
|---:|---:|
| 0 | 1 |
| 1 | 0 |

The NOT gate is the **logical complement** of its single input. It is
the fundamental inverting element in digital logic.

NOT has several important properties:

- `~0 = 1`
- `~1 = 0`
- `~~a = a` (double negation is the identity)
- `a & ~a = 0` (a signal AND its complement is always 0)
- `a | ~a = 1` (a signal OR its complement is always 1)

These properties make NOT the basis of:

- **Inversion** of any signal;
- **CMOS inverter**, which is the simplest and most widely used logic
  gate in integrated circuits;
- **De Morgan's laws**: `~(a & b) = ~a | ~b` and `~(a | b) = ~a & ~b`,
  which use NOT to convert between AND/OR and NAND/NOR forms;
- **Building any other gate from NAND or NOR**: for example, a NAND with
  both inputs tied together is `~(a & a) = ~a`, which is a NOT gate.

---

## How to run the example in OpenCircuitX

1. Start OpenCircuitX.
2. Select **Open Project**.
3. Navigate to:
   ```text
   C:\verilog\NOT\not_gate.ocxproj
   ```
4. Open the project.
5. Open `tb_not_gate.v` in the HDL Editor if it is not already active.
6. Press **F6** to run the simulation.

OpenCircuitX will:

- pass the project Verilog files to Icarus Verilog;
- compile the design and testbench;
- run the simulation with `vvp`;
- load the generated VCD waveform data;
- switch to the **Waveform** tab.

---

## Expected result

The simulation runs from 0 ns to 40 ns.

| Time interval | `a` | Expected `y` |
|---|---:|---:|
| 0 ns – 20 ns | 0 | **1** |
| 20 ns – 40 ns | 1 | **0** |

Therefore:

- `y` is high during the first 20 ns.
- `y` goes low at 20 ns.
- `y` remains low until the simulation ends at 40 ns.
- `y` is **high for 20 ns out of 40 ns**.

This confirms that the NOT gate is working correctly: `y` is always the
opposite of `a`.

In the Waveform tab, add or inspect these signals:

```text
a
y
```

A correct waveform should look like this:

```text
a  ____/----
y  ----\____
```

The exact drawing depends on the waveform viewer, but the important point is
that `y` is the complement of `a` at every instant.

---

## Comparison with the other basic-gate examples

This example is intentionally parallel to the other basic-gate examples,
so that all of them can be used together as a short lab on combinational
gates. The main differences from the two-input examples are:

- **One input instead of two**: `a` only, no `b`.
- **Two stimulus intervals instead of four**: `0` for 20 ns, then `1` for
  20 ns. Total simulation time is 40 ns, not 80 ns.
- **The testbench has two `initial` blocks of stimulus**, but the overall
  structure (initial values, `$dumpfile`/`$dumpvars`, stimulus, `$finish`)
  is the same.

| Aspect | AND | OR | NAND | NOR | XOR | EXOR | XNOR | NOT |
|---|---|---|---|---|---|---|---|---|
| Design file | `and_gate.v` | `or_gate.v` | `nand_gate.v` | `nor_gate.v` | `xor_gate.v` | `exor_gate.v` | `xnor_gate.v` | `not_gate.v` |
| Inputs | 2 | 2 | 2 | 2 | 2 | 2 | 2 | **1** |
| Operator | `&` | `|` | `~(a & b)` | `~(a | b)` | `^` | `^` | `~(a ^ b)` | `~a` |
| Output high when | both inputs are 1 | at least one input is 1 | at least one input is 0 | both inputs are 0 | inputs are different | inputs are different | inputs are equal | input is 0 |
| Output high for | last 20 ns | last 60 ns | first 60 ns | first 20 ns | middle 40 ns | middle 40 ns | first 20 ns + last 20 ns | first 20 ns |

Running all eight examples side by side completes the classical catalog of
two-input basic gates plus the inverter. A useful exercise is to check the
De Morgan identities by comparing the waveforms:

- `NAND(a, b)` should equal `OR(NOT(a), NOT(b))` at every instant.
- `NOR(a, b)` should equal `AND(NOT(a), NOT(b))` at every instant.

You can verify these by loading the corresponding VCD files or by adding a
second testbench that instantiates several gates at once.

---

## Generated files

After pressing **F6**, Icarus Verilog creates:

```text
tb_not_gate.vcd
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
   $dumpfile("tb_not_gate.vcd");
   $dumpvars(0, tb_not_gate);
   ```
2. The simulation actually ran to completion.
3. The file `tb_not_gate.vcd` exists in the project folder.
4. `tb_not_gate` is set as the simulation top level in the project file.

### The simulation stops immediately

Make sure the project is opened through `not_gate.ocxproj`, not by opening
only `not_gate.v`. The project file sets `TopEntity=tb_not_gate`, which is
required for the testbench to run.

### The output `y` is always high

Check that you have written `assign y = ~a;`. A common mistake is to write
`assign y = a;` (which is a buffer, not an inverter) and forget the `~`.

### The output `y` is always low

Check the same thing: the line must be `assign y = ~a;`, not `assign y = 0;`
or similar.

### The waveform shows `y` following `a` instead of complementing it

Check that the `~` operator is present in `not_gate.v`. The line must be:

```verilog
assign y = ~a;
```

and not:

```verilog
assign y = a;
```

### The simulation ends at 40 ns, not 100 ns

That is expected. The testbench calls `$finish` after the two stimulus
intervals (2 × 20 ns = 40 ns). The `RunTime=100ns` in the project file is
only the maximum allowed time; the effective end is driven by `$finish`.

---

## Optional: command-line verification

If Icarus Verilog is available on your `PATH`, you can also verify the
example outside OpenCircuitX:

```bat
cd C:\verilog\NOT
iverilog -g2012 -o not_gate_sim.vvp not_gate.v tb_not_gate.v
vvp not_gate_sim.vvp
```

This should produce `tb_not_gate.vcd` in the same folder.

---

## Summary

This example demonstrates the complete Verilog simulation flow in
OpenCircuitX:

```text
not_gate.v  +  tb_not_gate.v
        │
        ▼
   Icarus Verilog
        │
        ▼
   tb_not_gate.vcd
        │
        ▼
 OpenCircuitX Waveform tab
```

Expected result: `y` is high only when `a` is low; otherwise `y` is low.
This is the exact complement of the single input `a`.
