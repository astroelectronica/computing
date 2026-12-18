# OpenCircuitX Verilog Example: 2-Input XNOR Gate (Negated XOR)

## Overview

This is a minimal, complete OpenCircuitX example that demonstrates:

- writing a simple Verilog design module;
- writing a Verilog testbench for Icarus Verilog;
- generating a VCD waveform file;
- running the simulation from OpenCircuitX with **F6**;
- inspecting the result in the **Waveform** tab.

The design is a single 2-input XNOR gate:

```text
y = ~(a ^ b)
```

The output `y` is high when the two inputs are **equal**, and low when they
are **different**.

The XNOR gate is also known as:

- **Negated XOR** (XOR negada);
- **Equivalence gate** (EQUIV);
- **Coincidence gate** (COIN);
- **Biconditional** in Boolean algebra (`a ↔ b`).

It is the logical complement of the XOR gate.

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
XNOR\
├── xnor_gate.v          Design module
├── tb_xnor_gate.v       Testbench
├── xnor_gate.ocxproj    OpenCircuitX project file
└── README.md            This file
```

The `.ocxproj` file tells OpenCircuitX:

- which language is used;
- which files belong to the project;
- which file is the simulation top level;
- how long the simulation should run.

**Open the project through `xnor_gate.ocxproj`.** Do not open the `.v` files
on their own, because the project file defines the relationship between
the design and the testbench.

---

## Architecture of each file

### `xnor_gate.v`

This is the design under test.

It declares one module with two inputs and one output:

```verilog
module xnor_gate (
    input  wire a,
    input  wire b,
    output wire y
);
    assign y = ~(a ^ b);
endmodule
```

- `a` and `b` are scalar inputs.
- `y` is a scalar output.
- `assign y = ~(a ^ b);` describes purely combinational logic.
- There is no clock and no state. The output depends only on the current
  values of the inputs.

Because the module is combinational, the simulation result is easy to
interpret: `y` should be `1` when `a` and `b` are equal, and `0` when they
are different.

In Verilog, `^` is bitwise XOR and `~` is bitwise NOT. Combined,
`~(a ^ b)` is the XNOR function. Verilog also provides the `~^` operator
(`a ~^ b`) and the `^~` operator (`a ^~ b`), which are equivalent to
`~(a ^ b)`. This example uses `~(a ^ b)` because it is the most explicit
form: first XOR, then negate.

### `tb_xnor_gate.v`

This is the testbench. It has no ports and is not intended to be
synthesized. Its purpose is to generate stimulus and record waveforms.

It contains three `initial` blocks:

1. **Initial values**: sets `a = 0` and `b = 0`.
2. **Waveform dump**: requests a VCD file:
   ```verilog
   $dumpfile("tb_xnor_gate.vcd");
   $dumpvars(0, tb_xnor_gate);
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

The testbench instantiates the design as `DUT`:

```verilog
xnor_gate DUT (
    .a(a),
    .b(b),
    .y(y)
);
```

The simulation ends at `$finish`, which occurs after 80 ns.

### `xnor_gate.ocxproj`

This is an INI-style OpenCircuitX project file. The important fields are:

```ini
[Language]
Primary=Verilog
VerilogStandard=2001

[Files]
Count=2
File0=xnor_gate.v
File1=tb_xnor_gate.v

[Simulation]
TopEntity=tb_xnor_gate
RunTime=100ns
TimeResolution=1ns
```

Key points:

- `Primary=Verilog` selects the Verilog toolchain.
- `File0` is the design file.
- `File1` is the testbench.
- `TopEntity=tb_xnor_gate` tells OpenCircuitX to simulate the testbench,
  not the design module directly.
- `RunTime=100ns` is the maximum simulation time. The testbench itself
  calls `$finish` at 80 ns, so the effective simulation ends there.

### `README.md`

This file explains the example, the files, the expected result and the
execution procedure.

---

## How the XNOR gate works

The XNOR gate implements the truth table below:

| `a` | `b` | `y` |
|---:|---:|---:|
| 0 | 0 | 1 |
| 0 | 1 | 0 |
| 1 | 0 | 0 |
| 1 | 1 | 1 |

The XNOR gate is the **equality detector**: it outputs `1` when the two
inputs are equal, and `0` when they are different.

XNOR has several important properties:

- `a XNOR 0 = ~a`
- `a XNOR 1 = a`
- `a XNOR a = 1`
- `a XNOR ~a = 0`
- `a XNOR b = ~(a ^ b) = (a & b) | (~a & ~b)`
- `a XNOR b = b XNOR a` (commutative)
- `(a XNOR b) XNOR c = a XNOR (b XNOR c)` (associative)

These properties make XNOR useful for:

- **Equality comparators**: `a XNOR b` is `1` if and only if `a == b`;
- **Parity checkers** (inverted parity);
- **Phase detectors** in phase-locked loops (PLLs);
- **Two-bit adders**: the carry-out of a half-adder can be computed as
  `(a & b) | (~a & ~b)` for the complement, and XNOR is closely related
  to the sum logic.

---

## How to run the example in OpenCircuitX

1. Start OpenCircuitX.
2. Select **Open Project**.
3. Navigate to:
   ```text
   C:\verilog\XNOR\xnor_gate.ocxproj
   ```
4. Open the project.
5. Open `tb_xnor_gate.v` in the HDL Editor if it is not already active.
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

| Time interval | `a` | `b` | Expected `y` |
|---|---:|---:|---:|
| 0 ns – 20 ns | 0 | 0 | **1** |
| 20 ns – 40 ns | 0 | 1 | 0 |
| 40 ns – 60 ns | 1 | 0 | 0 |
| 60 ns – 80 ns | 1 | 1 | **1** |

Therefore:

- `y` is high during the first 20 ns.
- `y` goes low at 20 ns.
- `y` stays low during the middle 40 ns.
- `y` goes high again at 60 ns.
- `y` is **high for 40 ns out of 80 ns**, in two separate 20 ns pulses:
  one at the beginning (0–20 ns) and one at the end (60–80 ns).

This confirms that the XNOR gate is working correctly.

In the Waveform tab, add or inspect these signals:

```text
a
b
y
```

A correct waveform should look like this:

```text
a  ____/----\____
b  ____/----\____
y  --\____/----\--
```

The exact drawing depends on the waveform viewer, but the important point is
that `y` is high only when the inputs are equal (`00` and `11`), and low
when they are different (`01` and `10`).

---

## Comparison with the other basic-gate examples

This example is intentionally parallel to the other basic-gate examples,
so that all of them can be used together as a short lab on combinational
gates.

| Aspect | AND | OR | NAND | XOR | EXOR | XNOR |
|---|---|---|---|---|---|---|
| Design file | `and_gate.v` | `or_gate.v` | `nand_gate.v` | `xor_gate.v` | `exor_gate.v` | `xnor_gate.v` |
| Operator | `&` | `|` | `~(a & b)` | `^` | `^` | `~(a ^ b)` |
| Output high when | both inputs are 1 | at least one input is 1 | at least one input is 0 | inputs are different | inputs are different | inputs are equal |
| Output high for | last 20 ns | last 60 ns | first 60 ns | middle 40 ns | middle 40 ns | first 20 ns + last 20 ns |

Running all six examples side by side is a useful exercise:

- AND and NAND are inverses of each other.
- XOR and XNOR are inverses of each other.
- EXOR and XOR produce the **same waveform** (they are the same function).
- XNOR is the **exact complement** of XOR: where XOR is `1`, XNOR is `0`,
  and vice versa.
- OR and XNOR agree only for `00` and `11`; they differ for `01` and `10`.
- AND and XNOR agree only for `11`; they differ for `00`, `01` and `10`.

---

## Generated files

After pressing **F6**, Icarus Verilog creates:

```text
tb_xnor_gate.vcd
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
   $dumpfile("tb_xnor_gate.vcd");
   $dumpvars(0, tb_xnor_gate);
   ```
2. The simulation actually ran to completion.
3. The file `tb_xnor_gate.vcd` exists in the project folder.
4. `tb_xnor_gate` is set as the simulation top level in the project file.

### The simulation stops immediately

Make sure the project is opened through `xnor_gate.ocxproj`, not by opening
only `xnor_gate.v`. The project file sets `TopEntity=tb_xnor_gate`, which
is required for the testbench to run.

### The output `y` is always low

Check that you have written `assign y = ~(a ^ b);`. A common mistake is to
write `assign y = a ^ b;` (which is a XOR gate, not a XNOR gate) and forget
the negation.

### The output `y` is always high

Check the negation. If you wrote `assign y = ~(a ^ b);` but `y` is always
high, verify the stimulus. If `a` and `b` never differ, `y` will stay high.

### `y` is high in only one of the two intervals where it should be high

Check the stimulus timing. In this example, `y` should be high for `00`
(0–20 ns) and for `11` (60–80 ns). Both intervals must be present.

### The waveform looks like XOR instead of XNOR

Check that the `~` operator is present in `xnor_gate.v`. The line must be:

```verilog
assign y = ~(a ^ b);
```

and not:

```verilog
assign y = a ^ b;
```

---

## Optional: command-line verification

If Icarus Verilog is available on your `PATH`, you can also verify the
example outside OpenCircuitX:

```bat
cd C:\verilog\XNOR
iverilog -g2012 -o xnor_gate_sim.vvp xnor_gate.v tb_xnor_gate.v
vvp xnor_gate_sim.vvp
```

This should produce `tb_xnor_gate.vcd` in the same folder.

---

## Summary

This example demonstrates the complete Verilog simulation flow in
OpenCircuitX:

```text
xnor_gate.v  +  tb_xnor_gate.v
        │
        ▼
   Icarus Verilog
        │
        ▼
   tb_xnor_gate.vcd
        │
        ▼
 OpenCircuitX Waveform tab
```

Expected result: `y` is high only when the two inputs are equal;
otherwise `y` is low. This is the exact complement of the XOR gate.
