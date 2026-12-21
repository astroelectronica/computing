# OpenCircuitX Verilog Example: 2-Input OR Gate

## Overview

This is a minimal, complete OpenCircuitX example that demonstrates:

- writing a simple Verilog design module;
- writing a Verilog testbench for Icarus Verilog;
- generating a VCD waveform file;
- running the simulation from OpenCircuitX with **F6**;
- inspecting the result in the **Waveform** tab.

The design is a single 2-input OR gate:

```text
y = a | b
```

The output `y` is high when **at least one** of the two inputs is high.
It is low only when both inputs are low.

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
OR\
├── or_gate.v          Design module
├── tb_or_gate.v       Testbench
├── or_gate.ocxproj    OpenCircuitX project file
└── README.md          This file
```

The `.ocxproj` file tells OpenCircuitX:

- which language is used;
- which files belong to the project;
- which file is the simulation top level;
- how long the simulation should run.

**Open the project through `or_gate.ocxproj`.** Do not open the `.v` files
on their own, because the project file defines the relationship between
the design and the testbench.

---

## Architecture of each file

### `or_gate.v`

This is the design under test.

It declares one module with two inputs and one output:

```verilog
module or_gate (
    input  wire a,
    input  wire b,
    output wire y
);
    assign y = a | b;
endmodule
```

- `a` and `b` are scalar inputs.
- `y` is a scalar output.
- `assign y = a | b;` describes purely combinational logic.
- There is no clock and no state. The output depends only on the current
  values of the inputs.

Because the module is combinational, the simulation result is easy to
interpret: `y` should be `0` only when `a = 0` and `b = 0`; in all other
cases `y` should be `1`.

### `tb_or_gate.v`

This is the testbench. It has no ports and is not intended to be
synthesized. Its purpose is to generate stimulus and record waveforms.

It contains three `initial` blocks:

1. **Initial values**: sets `a = 0` and `b = 0`.
2. **Waveform dump**: requests a VCD file:
   ```verilog
   $dumpfile("tb_or_gate.vcd");
   $dumpvars(0, tb_or_gate);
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
or_gate DUT (
    .a(a),
    .b(b),
    .y(y)
);
```

The simulation ends at `$finish`, which occurs after 80 ns.

### `or_gate.ocxproj`

This is an INI-style OpenCircuitX project file. The important fields are:

```ini
[Language]
Primary=Verilog
VerilogStandard=2001

[Files]
Count=2
File0=or_gate.v
File1=tb_or_gate.v

[Simulation]
TopEntity=tb_or_gate
RunTime=100ns
TimeResolution=1ns
```

Key points:

- `Primary=Verilog` selects the Verilog toolchain.
- `File0` is the design file.
- `File1` is the testbench.
- `TopEntity=tb_or_gate` tells OpenCircuitX to simulate the testbench,
  not the design module directly.
- `RunTime=100ns` is the maximum simulation time. The testbench itself
  calls `$finish` at 80 ns, so the effective simulation ends there.

### `README.md`

This file explains the example, the files, the expected result and the
execution procedure.

---

## How the OR gate works

The OR gate implements the truth table below:

| `a` | `b` | `y` |
|---:|---:|---:|
| 0 | 0 | 0 |
| 0 | 1 | 1 |
| 1 | 0 | 1 |
| 1 | 1 | 1 |

In Verilog, the `|` operator is bitwise OR. Since `a`, `b` and `y` are
one-bit signals, bitwise OR and logical OR produce the same result here.

The OR gate is the logical dual of the AND gate:

- AND: `y = 1` only for `11`.
- OR : `y = 0` only for `00`.

---

## How to run the example in OpenCircuitX

1. Start OpenCircuitX.
2. Select **Open Project**.
3. Navigate to:
   ```text
   C:\verilog\OR\or_gate.ocxproj
   ```
4. Open the project.
5. Open `tb_or_gate.v` in the HDL Editor if it is not already active.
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
| 60 ns – 80 ns | 1 | 1 | **1** |

Therefore:

- `y` is low only during the first 20 ns.
- `y` goes high at 20 ns.
- `y` remains high for the rest of the simulation.
- The output `y` is **high for 60 ns out of 80 ns**.

This confirms that the OR gate is working correctly.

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
y  __/-----------
```

The exact drawing depends on the waveform viewer, but the important point is
that `y` is low only when both `a` and `b` are low; it is high in all other
cases.

---

## Comparison with the AND example

This example is intentionally parallel to the AND example, so that both
can be used together as a short lab on basic combinational gates.

| Aspect | AND example | OR example |
|---|---|---|
| Design file | `and_gate.v` | `or_gate.v` |
| Operator | `&` | `|` |
| Testbench file | `tb_and_gate.v` | `tb_or_gate.v` |
| Project file | `and_gate.ocxproj` | `or_gate.ocxproj` |
| Output high when | both inputs are 1 | at least one input is 1 |
| Output high for | last 20 ns | last 60 ns |

Running both examples side by side is a useful exercise: the only change
in the design is the operator (`&` becomes `|`), and the only change in
the expected waveform is when `y` is high.

---

## Generated files

After pressing **F6**, Icarus Verilog creates:

```text
tb_or_gate.vcd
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
   $dumpfile("tb_or_gate.vcd");
   $dumpvars(0, tb_or_gate);
   ```
2. The simulation actually ran to completion.
3. The file `tb_or_gate.vcd` exists in the project folder.
4. `tb_or_gate` is set as the simulation top level in the project file.

### The simulation stops immediately

Make sure the project is opened through `or_gate.ocxproj`, not by opening
only `or_gate.v`. The project file sets `TopEntity=tb_or_gate`, which is
required for the testbench to run.

### The output `y` is always high

Check that the testbench actually applies `a = 0` and `b = 0` at some point.
In this example, that happens during the first 20 ns. If `y` is high even
then, check that you have not accidentally used `&` instead of `|` in
`or_gate.v`.

### The output `y` is always low

Check that the stimulus timing is correct. The `01`, `10` and `11`
combinations should each be held for 20 ns. If the simulation ends at 0 ns
or the stimulus is not applied, `y` will remain low.

---

## Optional: command-line verification

If Icarus Verilog is available on your `PATH`, you can also verify the
example outside OpenCircuitX:

```bat
cd C:\verilog\OR
iverilog -g2012 -o or_gate_sim.vvp or_gate.v tb_or_gate.v
vvp or_gate_sim.vvp
```

This should produce `tb_or_gate.vcd` in the same folder.

---

## Summary

This example demonstrates the complete Verilog simulation flow in
OpenCircuitX:

```text
or_gate.v  +  tb_or_gate.v
        │
        ▼
   Icarus Verilog
        │
        ▼
   tb_or_gate.vcd
        │
        ▼
 OpenCircuitX Waveform tab
```

Expected result: `y` is low only when `a` and `b` are both low; otherwise
`y` is high.

