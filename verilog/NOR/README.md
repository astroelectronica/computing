# OpenCircuitX Verilog Example: 2-Input NOR Gate

## Overview

This is a minimal, complete OpenCircuitX example that demonstrates:

- writing a simple Verilog design module;
- writing a Verilog testbench for Icarus Verilog;
- generating a VCD waveform file;
- running the simulation from OpenCircuitX with **F6**;
- inspecting the result in the **Waveform** tab.

The design is a single 2-input NOR gate:

```text
y = ~(a | b)
```

The output `y` is high **only** when both inputs `a` and `b` are low.
In all other cases `y` is low.

The NOR gate is the inverted version of the OR gate. Like NAND, NOR is a
**universal gate**: any Boolean function can be built using only NOR gates.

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
NOR\
├── nor_gate.v          Design module
├── tb_nor_gate.v       Testbench
├── nor_gate.ocxproj    OpenCircuitX project file
└── README.md           This file
```

The `.ocxproj` file tells OpenCircuitX:

- which language is used;
- which files belong to the project;
- which file is the simulation top level;
- how long the simulation should run.

**Open the project through `nor_gate.ocxproj`.** Do not open the `.v` files
on their own, because the project file defines the relationship between
the design and the testbench.

---

## Architecture of each file

### `nor_gate.v`

This is the design under test.

It declares one module with two inputs and one output:

```verilog
module nor_gate (
    input  wire a,
    input  wire b,
    output wire y
);
    assign y = ~(a | b);
endmodule
```

- `a` and `b` are scalar inputs.
- `y` is a scalar output.
- `assign y = ~(a | b);` describes purely combinational logic.
- There is no clock and no state. The output depends only on the current
  values of the inputs.

Because the module is combinational, the simulation result is easy to
interpret: `y` should be `1` only when `a = 0` and `b = 0`; in all other
cases `y` should be `0`.

In Verilog, `|` is bitwise OR and `~` is bitwise NOT. Combined,
`~(a | b)` is the NOR function. Verilog also provides the `~|` operator
(`a ~| b`), which is equivalent to `~(a | b)`. This example uses
`~(a | b)` because it is the most explicit form: first OR, then negate.

### `tb_nor_gate.v`

This is the testbench. It has no ports and is not intended to be
synthesized. Its purpose is to generate stimulus and record waveforms.

It contains three `initial` blocks:

1. **Initial values**: sets `a = 0` and `b = 0`.
2. **Waveform dump**: requests a VCD file:
   ```verilog
   $dumpfile("tb_nor_gate.vcd");
   $dumpvars(0, tb_nor_gate);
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
nor_gate DUT (
    .a(a),
    .b(b),
    .y(y)
);
```

The simulation ends at `$finish`, which occurs after 80 ns.

### `nor_gate.ocxproj`

This is an INI-style OpenCircuitX project file. The important fields are:

```ini
[Language]
Primary=Verilog
VerilogStandard=2001

[Files]
Count=2
File0=nor_gate.v
File1=tb_nor_gate.v

[Simulation]
TopEntity=tb_nor_gate
RunTime=100ns
TimeResolution=1ns
```

Key points:

- `Primary=Verilog` selects the Verilog toolchain.
- `File0` is the design file.
- `File1` is the testbench.
- `TopEntity=tb_nor_gate` tells OpenCircuitX to simulate the testbench,
  not the design module directly.
- `RunTime=100ns` is the maximum simulation time. The testbench itself
  calls `$finish` at 80 ns, so the effective simulation ends there.

### `README.md`

This file explains the example, the files, the expected result and the
execution procedure.

---

## How the NOR gate works

The NOR gate implements the truth table below:

| `a` | `b` | `y` |
|---:|---:|---:|
| 0 | 0 | 1 |
| 0 | 1 | 0 |
| 1 | 0 | 0 |
| 1 | 1 | 0 |

The NOR gate is the **logical complement** of the OR gate:

- OR : `y = 0` only for `00`; `y = 1` for `01`, `10`, `11`.
- NOR: `y = 1` only for `00`; `y = 0` for `01`, `10`, `11`.

NOR is a **universal gate**: with enough NOR gates you can build NOT,
AND, OR, XOR and, in fact, any Boolean function. In CMOS technology,
NOR gates are often preferred over NAND gates because the series stack
is formed by the slower PMOS transistors only in the pull-up network,
which can be advantageous in some circuit topologies.

---

## How to run the example in OpenCircuitX

1. Start OpenCircuitX.
2. Select **Open Project**.
3. Navigate to:
   ```text
   C:\verilog\NOR\nor_gate.ocxproj
   ```
4. Open the project.
5. Open `tb_nor_gate.v` in the HDL Editor if it is not already active.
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
| 60 ns – 80 ns | 1 | 1 | 0 |

Therefore:

- `y` is high during the first 20 ns.
- `y` goes low at 20 ns.
- `y` remains low for the rest of the simulation.
- The output `y` is **high only for the first 20 ns** of the simulation.

This confirms that the NOR gate is working correctly.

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
y  --\___________
```

The exact drawing depends on the waveform viewer, but the important point is
that `y` is high only during the initial interval, when both `a` and `b`
are low.

---

## Comparison with the other basic-gate examples

This example is intentionally parallel to the other basic-gate examples,
so that all of them can be used together as a short lab on combinational
gates.

| Aspect | AND | OR | NAND | NOR | XOR | EXOR | XNOR |
|---|---|---|---|---|---|---|---|
| Design file | `and_gate.v` | `or_gate.v` | `nand_gate.v` | `nor_gate.v` | `xor_gate.v` | `exor_gate.v` | `xnor_gate.v` |
| Operator | `&` | `|` | `~(a & b)` | `~(a | b)` | `^` | `^` | `~(a ^ b)` |
| Output high when | both inputs are 1 | at least one input is 1 | at least one input is 0 | both inputs are 0 | inputs are different | inputs are different | inputs are equal |
| Output high for | last 20 ns | last 60 ns | first 60 ns | first 20 ns | middle 40 ns | middle 40 ns | first 20 ns + last 20 ns |

Running all seven examples side by side is a useful exercise:

- AND and NAND are inverses of each other.
- OR and NOR are inverses of each other.
- XOR and XNOR are inverses of each other.
- EXOR and XOR produce the same waveform (same function).
- OR and AND agree only for `00` and `11`.
- NOR and NAND agree only for `01` and `10`.
- NOR is the dual of NAND: NOR is high only for `00`; NAND is low only
  for `11`.

A useful sanity check: the waveforms of the seven gates, taken together,
cover every possible truth-table pattern for a 2-input gate.

---

## Generated files

After pressing **F6**, Icarus Verilog creates:

```text
tb_nor_gate.vcd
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
   $dumpfile("tb_nor_gate.vcd");
   $dumpvars(0, tb_nor_gate);
   ```
2. The simulation actually ran to completion.
3. The file `tb_nor_gate.vcd` exists in the project folder.
4. `tb_nor_gate` is set as the simulation top level in the project file.

### The simulation stops immediately

Make sure the project is opened through `nor_gate.ocxproj`, not by opening
only `nor_gate.v`. The project file sets `TopEntity=tb_nor_gate`, which is
required for the testbench to run.

### The output `y` is always low

Check that you have written `assign y = ~(a | b);`. A common mistake is to
write `assign y = a | b;` (which is an OR gate, not a NOR gate) and forget
the negation.

### The output `y` is always high

Check the negation. If you wrote `assign y = ~(a | b);` but `y` is always
high, verify the stimulus. If `a` and `b` never go high together, `y` will
stay high only if the inputs are never both 0... verify that the testbench
actually applies `01`, `10` and `11` after the initial `00`.

### The waveform looks like OR instead of NOR

Check that the `~` operator is present in `nor_gate.v`. The line must be:

```verilog
assign y = ~(a | b);
```

and not:

```verilog
assign y = a | b;
```

---

## Optional: command-line verification

If Icarus Verilog is available on your `PATH`, you can also verify the
example outside OpenCircuitX:

```bat
cd C:\verilog\NOR
iverilog -g2012 -o nor_gate_sim.vvp nor_gate.v tb_nor_gate.v
vvp nor_gate_sim.vvp
```

This should produce `tb_nor_gate.vcd` in the same folder.

---

## Summary

This example demonstrates the complete Verilog simulation flow in
OpenCircuitX:

```text
nor_gate.v  +  tb_nor_gate.v
        │
        ▼
   Icarus Verilog
        │
        ▼
   tb_nor_gate.vcd
        │
        ▼
 OpenCircuitX Waveform tab
```

Expected result: `y` is high only when `a` and `b` are both low;
otherwise `y` is low.
