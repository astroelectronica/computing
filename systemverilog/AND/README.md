# OpenCircuitX SystemVerilog Example: 2-Input AND Gate

## Overview

This is a minimal, complete OpenCircuitX example that demonstrates:

- writing a simple **SystemVerilog** design module;
- writing a SystemVerilog testbench for Icarus Verilog;
- generating a VCD waveform file;
- running the simulation from OpenCircuitX with **F6**;
- inspecting the result in the **Waveform** tab;
- **configuring OpenCircuitX to compile SystemVerilog** with the
  `-g2012` flag (via a wrapper script).

The design is a single 2-input AND gate:

```systemverilog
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
| Icarus Verilog | `iverilog.exe` | Compiles the SystemVerilog files |
| Icarus runtime | `vvp.exe` | Runs the compiled simulation |

The easiest way to obtain both is to install **OSS CAD Suite**, which
bundles Icarus Verilog, Yosys, nextpnr and other tools in one download.

After installing OSS CAD Suite, configure the paths in OpenCircuitX:

1. Open **Tools > Settings**.
2. Locate the Icarus Verilog / simulation settings.
3. Point the compiler to `...\oss-cad-suite\bin\iverilog.exe`.
4. Point the runtime to `...\oss-cad-suite\bin\vvp.exe`.
5. Save the settings.

### SystemVerilog requires `-g2012`

Icarus Verilog compiles SystemVerilog only when the `-g2012` flag is
passed. Without it, the compiler rejects `logic` with the error:

```text
Net data type requires SystemVerilog.
```

OpenCircuitX does **not** pass `-g2012` automatically in all versions.
The solution is a **wrapper script** that adds the flag and then calls
`iverilog.exe` with the original arguments.

#### Wrapper script

Create a file called `iverilog-g2012.bat` next to `iverilog.exe` (for
example, `C:\oss-cad-suite\bin\iverilog-g2012.bat`) with this content:

```bat
@echo off
"C:\oss-cad-suite\bin\iverilog.exe" -g2012 %*
```

Then, in OpenCircuitX, go to **Tools > Settings** and point the Icarus
Verilog compiler to the wrapper instead of the original executable:

```text
C:\oss-cad-suite\bin\iverilog-g2012.bat
```

Save the settings, reopen the project and press **F6**. The wrapper will
add `-g2012` on every compilation, so all SystemVerilog files in the
repository will work.

> **Note on `-s tb_<name>`**: If the VCD file is not generated (the
> Waveform tab is empty), the testbench may not be selected as the top
> level. In that case, add `-s tb_and_gate` to the wrapper (temporarily,
> for this example):
>
> ```bat
> @echo off
> "C:\oss-cad-suite\bin\iverilog.exe" -g2012 -s tb_and_gate %*
> ```
>
> Remember that `-s tb_and_gate` is specific to this example. For a
> generic wrapper, leave only `-g2012`.

---

## Project structure

```text
AND_SV\
├── and_gate.sv           Design module (SystemVerilog)
├── tb_and_gate.sv        Testbench (SystemVerilog)
├── and_gate.ocxproj      OpenCircuitX project file
└── README.md             This file
```

The `.ocxproj` file tells OpenCircuitX:

- which language is used (`Primary=Verilog`);
- which files belong to the project;
- which file is the simulation top level;
- how long the simulation should run.

**Open the project through `and_gate.ocxproj`.** Do not open the `.sv`
files on their own, because the project file defines the relationship
between the design and the testbench.

---

## Architecture of each file

### `and_gate.sv`

This is the design under test. It declares one module with two inputs
and one output, all of type `logic`:

```systemverilog
module and_gate (
    input  logic a,
    input  logic b,
    output logic y
);
    assign y = a & b;
endmodule
```

- `a` and `b` are scalar inputs of type `logic`.
- `y` is a scalar output of type `logic`.
- `assign y = a & b;` describes purely combinational logic.
- There is no clock and no state. The output depends only on the current
  values of the inputs.

Because the module is combinational, the simulation result is easy to
interpret: `y` should be `1` exactly when `a = 1` and `b = 1`.

### `tb_and_gate.sv`

This is the testbench. It has no ports and is not intended to be
synthesized. Its purpose is to generate stimulus and record waveforms.

It contains three `initial` blocks:

1. **Initial values**: sets `a = 0` and `b = 0`.
2. **Waveform dump**: requests a VCD file:
   ```systemverilog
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

```systemverilog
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
VerilogStandard=2012

[Files]
Count=2
File0=and_gate.sv
File1=tb_and_gate.sv

[Simulation]
TopEntity=tb_and_gate
RunTime=100ns
TimeResolution=1ns
```

Key points:

- `Primary=Verilog` selects the Verilog/SystemVerilog toolchain (Icarus).
- `VerilogStandard=2012` is the setting that tells OpenCircuitX to use
  SystemVerilog-compatible parsing.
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

In SystemVerilog, the `&` operator is bitwise AND. Since `a`, `b` and
`y` are one-bit `logic` signals, bitwise AND and logical AND produce the
same result here.

---

## How to run the example in OpenCircuitX

1. Start OpenCircuitX.
2. Select **Open Project**.
3. Navigate to:
   ```text
   C:\verilog\AND_SV\and_gate.ocxproj
   ```
4. Open the project.
5. Open `tb_and_gate.sv` in the HDL Editor if it is not already active.
6. Press **F6** to run the simulation.

OpenCircuitX will:

- pass the project SystemVerilog files to the wrapper, which adds
  `-g2012` and calls Icarus Verilog;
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

The exact drawing depends on the waveform viewer, but the important point
is that `y` is high only while both `a` and `b` are high.

The result is **identical** to the Verilog example, as expected.

---

## Why the RTL View does not show a schematic

In the current OpenCircuitX versions, the **RTL View** parses **VHDL only**.
It does not generate a schematic from Verilog or SystemVerilog source,
and it does not read Yosys synthesis output.

Therefore, for this SystemVerilog example:

- the **HDL Editor** works;
- the **Waveform Viewer** works;
- the **RTL View** will not show a gate-level schematic.

This is a documented limitation of OpenCircuitX, not an error in the
example. To inspect a SystemVerilog design graphically, use an external
flow such as Yosys followed by `netlistsvg`, or use a VHDL equivalent
for the RTL View.

---

## Troubleshooting

### `F6` does nothing or reports that the simulator is not found

Configure the Icarus Verilog paths:

1. Open **Tools > Settings**.
2. Set `iverilog` to the path of `iverilog-g2012.bat` (the wrapper).
3. Set `vvp` to the path of `vvp.exe`.
4. Save and try again.

If you use OSS CAD Suite, both executables are in its `bin` folder.

### Compilation error: `Net data type requires SystemVerilog`

This error means that Icarus Verilog is compiling in Verilog-2001 mode.
The `logic` keyword is SystemVerilog and requires `-g2012`.

Solutions:

1. **Use the wrapper** (`iverilog-g2012.bat`) as described in the
   Requirements section.
2. Check that **Tools > Settings** points to the wrapper, not to the
   original `iverilog.exe`.
3. If you compile from the command line, include `-g2012`:
   ```bat
   iverilog -g2012 -o and_gate_sim.vvp and_gate.sv tb_and_gate.sv
   ```

### The VCD file is not generated (Waveform tab is empty)

This can happen if the testbench is not selected as the top level. Try
adding `-s tb_and_gate` to the wrapper:

```bat
@echo off
"C:\oss-cad-suite\bin\iverilog.exe" -g2012 -s tb_and_gate %*
```

Alternatively, from the command line:

```bat
iverilog -g2012 -s tb_and_gate -o and_gate_sim.vvp and_gate.sv tb_and_gate.sv
vvp and_gate_sim.vvp
```

The `-s tb_and_gate` flag forces `tb_and_gate` to be the root module.
Without it, Icarus may choose `and_gate` as the top and the testbench
`initial` block (which contains `$dumpfile`) never runs.

### Compilation error: syntax error in `.sv` file

Check that the file extension is `.sv` and that the wrapper is being
used. If OpenCircuitX is calling `iverilog.exe` directly without
`-g2012`, the error will persist. Verify the path in **Tools >
Settings**.

### `logic` not recognized

`logic` is a SystemVerilog keyword. If the compiler says it is not
recognized, it means it is running in Verilog-2001 mode instead of
SystemVerilog mode. Check the `-g2012` flag (via the wrapper) or the
`VerilogStandard=2012` setting in the `.ocxproj` file.

### The simulation stops immediately

Make sure the project is opened through `and_gate.ocxproj`, not by
opening only `and_gate.sv`. The project file sets
`TopEntity=tb_and_gate`, which is required for the testbench to run.

### The output `y` is never high

Check that the testbench actually applies `a = 1` and `b = 1` at some
point. In this example, that happens during the final 20 ns.

### The output `y` is high for longer than expected

Check the stimulus timing. In this example, the `11` combination is held
for exactly 20 ns before `$finish`.

---

## Optional: command-line verification

If Icarus Verilog is available on your `PATH`, you can also verify the
example outside OpenCircuitX:

```bat
cd C:\verilog\AND_SV
iverilog -g2012 -s tb_and_gate -o and_gate_sim.vvp and_gate.sv tb_and_gate.sv
vvp and_gate_sim.vvp
```

This should produce `tb_and_gate.vcd` in the same folder.

---

## Summary

This example demonstrates the complete SystemVerilog simulation flow in
OpenCircuitX, and it is the **SystemVerilog counterpart** of the Verilog
`AND` example and the VHDL `AND_VHDL` example:

```text
and_gate.sv  +  tb_and_gate.sv
        │
        ▼
  iverilog-g2012.bat  (wrapper)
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

Expected result: `y` is high only when `a` and `b` are both high — the
same result as the Verilog and VHDL examples. The difference is in the
language: SystemVerilog uses `logic` instead of `wire`/`reg`, and adds
many features on top of Verilog-2001 (always_comb, always_ff, enum,
typedef, interfaces, assertions...). For a minimal AND gate, none of
those features are needed, but they become valuable as designs grow.

**Important**: SystemVerilog requires `-g2012` in Icarus Verilog. Use
the wrapper script described in the Requirements section to make
OpenCircuitX pass the flag automatically.