# OpenCircuitX Verilog Example: 2-Input XOR Gate

## Overview

This is a minimal, complete OpenCircuitX example that demonstrates:

- writing a simple Verilog design module;
- writing a Verilog testbench for Icarus Verilog;
- generating a VCD waveform file;
- running the simulation from OpenCircuitX with **F6**;
- inspecting the result in the **Waveform** tab.

The design is a single 2-input XOR gate:

```text
y = a ^ b
```

The output `y` is high when the two inputs are **different**, and low when
they are **equal**.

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
XOR\
├── xor_gate.v          Design module
├── tb_xor_gate.v       Testbench
├── xor_gate.ocxproj    OpenCircuitX project file
└── README.md           This file
```

The `.ocxproj` file tells OpenCircuitX:

- which language is used;
- which files belong to the project;
- which file is the simulation top level;
- how long the simulation should run.

**Open the project through `xor_gate.ocxproj`.** Do not open the `.v` files
on their own, because the project file defines the relationship between
the design and the testbench.

---

## Architecture of each file

### `xor_gate.v`

This is the design under test.

It declares one module with two inputs and one output:

```verilog
module xor_gate (
    input  wire a,
    input  wire b,
    output wire y
);
    assign y = a ^ b;
endmodule
```

- `a` and `b` are scalar inputs.
- `y` is a scalar output.
- `assign y = a ^ b;` describes purely combinational logic.
- There is no clock and no state. The output depends only on the current
  values of the inputs.

Because the module is combinational, the simulation result is easy to
interpret: `y` should be `1` when `a` and `b` are different, and `0` when
they are equal.

In Verilog, the `^` operator is bitwise XOR. Since `a`, `b` and `y` are
one-bit signals, bitwise XOR and logical XOR produce the same result here.

### `tb_xor_gate.v`

This is the testbench. It has no ports and is not intended to be
synthesized. Its purpose is to generate stimulus and record waveforms.

It contains three `initial` blocks:

1. **Initial values**: sets `a = 0` and `b = 0`.
2. **Waveform dump**: requests a VCD file:
   ```verilog
   $dumpfile("tb_xor_gate.vcd");
   $dumpvars(0, tb_xor_gate);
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
xor_gate DUT (
    .a(a),
    .b(b),
    .y(y)
);
```

The simulation ends at `$finish`, which occurs after 80 ns.

### `xor_gate.ocxproj`

This is an INI-style OpenCircuitX project file. The important fields are:

```ini
[Language]
Primary=Verilog
VerilogStandard=2001

[Files]
Count=2
File0=xor_gate.v
File1=tb_xor_gate.v

[Simulation]
TopEntity=tb_xor_gate
RunTime=100ns
TimeResolution=1ns
```

Key points:

- `Primary=Verilog` selects the Verilog toolchain.
- `File0` is the design file.
- `File1` is the testbench.
- `TopEntity=tb_xor_gate` tells OpenCircuitX to simulate the testbench,
  not the design module directly.
- `RunTime=100ns` is the maximum simulation time. The testbench itself
  calls `$finish` at 80 ns, so the effective simulation ends there.

### `README.md`

This file explains the example, the files, the expected result and the
execution procedure.

---

## How the XOR gate works

The XOR gate implements the truth table below:

| `a` | `b` | `y` |
|---:|---:|---:|
| 0 | 0 | 0 |
| 0 | 1 | 1 |
| 1 | 0 | 1 |
| 1 | 1 | 0 |

The XOR gate is the **inequality detector**: it outputs `1` when the two
inputs differ, and `0` when they are the same.

XOR has several important properties:

- `a ^ 0 = a`
- `a ^ 1 = ~a`
- `a ^ a = 0`
- `a ^ b = b ^ a` (commutative)
- `(a ^ b) ^ c = a ^ (b ^ c)` (associative)

These properties make XOR the basis of:

- **Parity generators and checkers** (odd/even number of 1s);
- **Adders**: the sum bit of a half-adder is `a ^ b`, and a full-adder
  uses XOR for the sum bit;
- **Comparators**: `a ^ b` is zero if and only if `a == b`;
- **Cryptographic functions** (the one-time pad is just XOR with a key).

---

## How to run the example in OpenCircuitX

1. Start OpenCircuitX.
2. Select **Open Project**.
3. Navigate to:
   ```text
   C:\verilog\XOR\xor_gate.ocxproj
   ```
4. Open the project.
5. Open `tb_xor_gate.v` in the HDL Editor if it is not already active.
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
| 0 ns – 20 ns | 0 | 0 | 0 |
| 20 ns – 40 ns | 0 | 1 | **1** |
| 40 ns – 60 ns | 1 | 0 | **1** |
| 60 ns – 80 ns | 1 | 1 | 0 |

Therefore:

- `y` is low during the first 20 ns.
- `y` goes high at 20 ns.
- `y` stays high during the middle 40 ns.
- `y` goes low again at 60 ns.
- `y` is **high for 40 ns out of 80 ns**, in two separate 20 ns pulses
  that are actually contiguous (from 20 ns to 60 ns).

This confirms that the XOR gate is working correctly.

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
y  __/----\______
```

The exact drawing depends on the waveform viewer, but the important point is
that `y` is high only during the two middle intervals, when the inputs are
different (`01` and `10`).

---

## Comparison with the AND, OR and NAND examples

This example is intentionally parallel to the other basic-gate examples,
so that all four can be used together as a short lab on combinational
gates.

| Aspect | AND | OR | NAND | XOR |
|---|---|---|---|---|
| Design file | `and_gate.v` | `or_gate.v` | `nand_gate.v` | `xor_gate.v` |
| Operator | `&` | `|` | `~(a & b)` | `^` |
| Output high when | both inputs are 1 | at least one input is 1 | at least one input is 0 | inputs are different |
| Output high for | last 20 ns | last 60 ns | first 60 ns | middle 40 ns (20–60 ns) |
| Output low for | first 60 ns | first 20 ns | last 20 ns | first 20 ns and last 20 ns |

Running the four examples side by side is a useful exercise:

- AND and NAND are inverses of each other.
- OR and AND agree only when the inputs are equal (`00` or `11`).
- XOR is `1` exactly when AND and OR differ (`01` and `10`).

This is a good way to visualize the relationships between the basic
Boolean functions.

---

## Generated files

After pressing **F6**, Icarus Verilog creates:

```text
tb_xor_gate.vcd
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
   $dumpfile("tb_xor_gate.vcd");
   $dumpvars(0, tb_xor_gate);
   ```
2. The simulation actually ran to completion.
3. The file `tb_xor_gate.vcd` exists in the project folder.
4. `tb_xor_gate` is set as the simulation top level in the project file.

### The simulation stops immediately

Make sure the project is opened through `xor_gate.ocxproj`, not by opening
only `xor_gate.v`. The project file sets `TopEntity=tb_xor_gate`, which is
required for the testbench to run.

### The output `y` is always low

Check that you have written `assign y = a ^ b;` (not `&` or `|`). A common
mistake is to confuse `^` (XOR) with `&` (AND) or `|` (OR).

### The output `y` is always high

Check that the testbench actually applies equal inputs at some point
(`00` or `11`). If the simulation ends at 0 ns or the stimulus is not
applied, `y` may remain at its initial value.

### `y` goes high in only one of the two middle intervals

Check the stimulus timing. In this example, both `01` and `10` should be
held for 20 ns each, so `y` should be high continuously from 20 ns to 60 ns.

---

## Optional: command-line verification

If Icarus Verilog is available on your `PATH`, you can also verify the
example outside OpenCircuitX:

```bat
cd C:\verilog\XOR
iverilog -g2012 -o xor_gate_sim.vvp xor_gate.v tb_xor_gate.v
vvp xor_gate_sim.vvp
```

This should produce `tb_xor_gate.vcd` in the same folder.

---

## Summary

This example demonstrates the complete Verilog simulation flow in
OpenCircuitX:

```text
xor_gate.v  +  tb_xor_gate.v
        │
        ▼
   Icarus Verilog
        │
        ▼
   tb_xor_gate.vcd
        │
        ▼
 OpenCircuitX Waveform tab
```

Expected result: `y` is high only when the two inputs are different;
otherwise `y` is low.
