# OpenCircuitX Verilog Example: 2-Input AND Gate

## Overview

This is a minimal, complete OpenCircuitX example that demonstrates:

- writing a simple Verilog design module;
- writing a Verilog testbench for Icarus Verilog;
- generating a VCD waveform file;
- running the simulation from OpenCircuitX with **F6**;
- inspecting the result in the **Waveform** tab.

The design is a single 2-input AND gate:

```text
y = a & b
```

The output `y` is high only when both inputs `a` and `b` are high.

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
AND\
├── and_gate.v          Design module
├── tb_and_gate.v       Testbench
├── and_gate.ocxproj    OpenCircuitX project file
└── README.md           This file
```

The `.ocxproj` file is what tells OpenCircuitX:

- which language is used;
- which files belong to the project;
- which file is the simulation top level;
- how long the simulation should run.

**Open the project through `and_gate.ocxproj`.** Do not open the `.v` files
on their own, because the project file defines the relationship between the
design and the testbench.

---

## Architecture of each file

### `and_gate.v`

This is the design under test.

It declares one module with two inputs and one output:

```verilog
module and_gate (
    input  wire a,
    input  wire b,
    output wire y
);
    assign y = a & b;
endmodule
```

- `a` and `b` are scalar inputs.
- `y` is a scalar output.
- `assign y = a & b;` describes purely combinational logic.
- There is no clock and no state. The output depends only on the current
  values of the inputs.

Because the module is combinational, the simulation result is easy to
interpret: `y` should be `1` exactly when `a = 1` and `b = 1`.

### `tb_and_gate.v`

This is the testbench. It has no ports and is not intended to be synthesized.
Its purpose is to generate stimulus and record waveforms.

It contains three `initial` blocks:

1. **Initial values**: sets `a = 0` and `b = 0`.
2. **Waveform dump**: requests a VCD file:
   ```verilog
   $dumpfile("tb_and_gate.vcd");
   $dumpvars(0, tb_and_gate);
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
and_gate DUT (
    .a(a),
    .b(b),
    .y(y)
);
```

The simulation ends at `$finish`, which occurs after 80 ns.

### `and_gate.ocxproj`

This is an INI-style OpenCircuitX project file. The important fields are:

```ini
[Language]
Primary=Verilog
VerilogStandard=2001

[Files]
Count=2
File0=and_gate.v
File1=tb_and_gate.v

[Simulation]
TopEntity=tb_and_gate
RunTime=100ns
TimeResolution=1ns
```

Key points:

- `Primary=Verilog` selects the Verilog toolchain.
- `File0` is the design file.
- `File1` is the testbench.
- `TopEntity=tb_and_gate` tells OpenCircuitX to simulate the testbench,
  not the design module directly.
- `RunTime=100ns` is the maximum simulation time. The testbench itself
  calls `$finish` at 80 ns, so the effective simulation ends there.

### `README.md`

This file explains the example, the files, the expected result and the
execution procedure.

---

## How the AND gate works

The AND gate implements the truth table below:

| `a` | `b` | `y` |
|---:|---:|---:|
| 0 | 0 | 0 |
| 0 | 1 | 0 |
| 1 | 0 | 0 |
| 1 | 1 | 1 |

In Verilog, the `&` operator is bitwise AND. Since `a`, `b` and `y` are
one-bit signals, bitwise AND and logical AND produce the same result here.

---

## How to run the example in OpenCircuitX

1. Start OpenCircuitX.
2. Select **Open Project**.
3. Navigate to:
   ```text
   C:\verilog\AND\and_gate.ocxproj
   ```
4. Open the project.
5. Open `tb_and_gate.v` in the HDL Editor if it is not already active.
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
| 20 ns – 40 ns | 0 | 1 | 0 |
| 40 ns – 60 ns | 1 | 0 | 0 |
| 60 ns – 80 ns | 1 | 1 | **1** |

Therefore:

- `y` is low for the first 60 ns.
- `y` goes high at 60 ns.
- `y` remains high until the simulation ends at 80 ns.
- The high interval is the **last 20 ns** of the simulation.

This confirms that the AND gate is working correctly.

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
y  ________/----
```

The exact drawing depends on the waveform viewer, but the important point is
that `y` is high only while both `a` and `b` are high.

---

## Generated files

After pressing **F6**, Icarus Verilog creates:

```text
tb_and_gate.vcd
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
   $dumpfile("tb_and_gate.vcd");
   $dumpvars(0, tb_and_gate);
   ```
2. The simulation actually ran to completion.
3. The file `tb_and_gate.vcd` exists in the project folder.
4. `tb_and_gate` is set as the simulation top level in the project file.

### The simulation stops immediately

Make sure the project is opened through `and_gate.ocxproj`, not by opening
only `and_gate.v`. The project file sets `TopEntity=tb_and_gate`, which is
required for the testbench to run.

### The output `y` is never high

Check that the testbench actually applies `a = 1` and `b = 1` at some point.
In this example, that happens during the final 20 ns.

### The output `y` is high for longer than expected

Check the stimulus timing. In this example, the `11` combination is held for
exactly 20 ns before `$finish`.

---

## Optional: command-line verification

If Icarus Verilog is available on your `PATH`, you can also verify the
example outside OpenCircuitX:

```bat
cd C:\verilog\AND
iverilog -g2012 -o and_gate_sim.vvp and_gate.v tb_and_gate.v
vvp and_gate_sim.vvp
```

This should produce `tb_and_gate.vcd` in the same folder.

---

## Summary

This example demonstrates the complete Verilog simulation flow in
OpenCircuitX:

```text
and_gate.v  +  tb_and_gate.v
        │
        ▼
   Icarus Verilog
        │
        ▼
   tb_and_gate.vcd
        │
        ▼
 OpenCircuitX Waveform tab
```

Expected result: `y` is high only when `a` and `b` are both high.
