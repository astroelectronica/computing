\# OpenCircuitX Verilog Example: Moore FSM — "101" Sequence Detector



\## Overview



This is a complete OpenCircuitX example that demonstrates:



\- writing a \*\*finite state machine (FSM)\*\* in Verilog;

\- the \*\*two-always-block pattern\*\* (one sequential for the state

&#x20; register, one combinational for the next-state and output logic);

\- using \*\*`localparam`\*\* to encode the states with meaningful names;

\- \*\*Moore\*\* output: the output depends only on the current state;

\- \*\*overlap handling\*\*: after detecting "101", the last bit of the

&#x20; sequence can be reused as the first bit of the next detection;

\- writing a Verilog testbench with a generated clock and a serial

&#x20; stimulus;

\- generating a VCD waveform file;

\- running the simulation from OpenCircuitX with \*\*F6\*\*;

\- inspecting the result in the \*\*Waveform\*\* tab.



The design is a \*\*Moore FSM that detects the sequence "101"\*\* on a

serial input `din`:



```text

On each rising clock edge, if din is the next bit of the sequence:

&#x20;  S0 (IDLE)    --1--> S1 (GOT\_1)

&#x20;  S1 (GOT\_1)   --0--> S2 (GOT\_10)

&#x20;  S2 (GOT\_10)  --1--> S3 (DETECTED)   --> dout = 1

&#x20;  S3 (DETECTED)--0--> S2 (GOT\_10)     --> dout = 0 (overlap)

&#x20;  S3 (DETECTED)--1--> S1 (GOT\_1)      --> dout = 0 (overlap)

```



`dout` is high only while the FSM is in state `S3` (DETECTED).



\---



\## Requirements



\### OpenCircuitX



\- OpenCircuitX 1.1.0 or later is recommended.

\- The example was written for the Icarus Verilog simulation path.



\### Simulation tools



OpenCircuitX needs these two executables:



| Tool | Executable | Purpose |

|---|---|---|

| Icarus Verilog | `iverilog.exe` | Compiles the Verilog files |

| Icarus runtime | `vvp.exe` | Runs the compiled simulation |



The easiest way to obtain both is to install \*\*OSS CAD Suite\*\*, which

bundles Icarus Verilog, Yosys, nextpnr and other tools in one download.



After installing OSS CAD Suite, configure the paths in OpenCircuitX:



1\. Open \*\*Tools > Settings\*\*.

2\. Locate the Icarus Verilog / simulation settings.

3\. Point the compiler to `...\\oss-cad-suite\\bin\\iverilog.exe`.

4\. Point the runtime to `...\\oss-cad-suite\\bin\\vvp.exe`.

5\. Save the settings.



If `iverilog` and `vvp` are already on your Windows `PATH`, OpenCircuitX

should find them automatically.



\---



\## Project structure



```text

FSM\_101\\

├── fsm\_101.v          Design module (Moore FSM)

├── tb\_fsm\_101.v       Testbench

├── fsm\_101.ocxproj    OpenCircuitX project file

└── README.md          This file

```



The `.ocxproj` file tells OpenCircuitX:



\- which language is used;

\- which files belong to the project;

\- which file is the simulation top level;

\- how long the simulation should run.



\*\*Open the project through `fsm\_101.ocxproj`.\*\* Do not open the `.v`

files on their own, because the project file defines the relationship

between the design and the testbench.



\---



\## Architecture of each file



\### `fsm\_101.v`



This is the design under test. It is a \*\*single module\*\* that

implements a Moore FSM with 4 states, 2 state bits, one serial input

and one registered output:



```verilog

module fsm\_101 (

&#x20;   input  wire clk,

&#x20;   input  wire rst,

&#x20;   input  wire din,

&#x20;   output reg  dout

);

&#x20;   localparam S0 = 2'b00;

&#x20;   localparam S1 = 2'b01;

&#x20;   localparam S2 = 2'b10;

&#x20;   localparam S3 = 2'b11;



&#x20;   reg \[1:0] state;

&#x20;   reg \[1:0] next\_state;



&#x20;   always @(posedge clk or posedge rst) begin

&#x20;       if (rst) state <= S0;

&#x20;       else     state <= next\_state;

&#x20;   end



&#x20;   always @(\*) begin

&#x20;       next\_state = state;

&#x20;       dout       = 1'b0;



&#x20;       case (state)

&#x20;           S0: next\_state = din ? S1 : S0;

&#x20;           S1: next\_state = din ? S1 : S2;

&#x20;           S2: next\_state = din ? S3 : S0;

&#x20;           S3: begin

&#x20;               dout       = 1'b1;

&#x20;               next\_state = din ? S1 : S2;

&#x20;           end

&#x20;           default: next\_state = S0;

&#x20;       endcase

&#x20;   end

endmodule

```



Key points:



\- \*\*`localparam S0 = 2'b00; ...`\*\*: names for the four states. Unlike

&#x20; `parameter`, these cannot be overridden at instantiation. They are

&#x20; internal constants of the design.

\- \*\*`reg \[1:0] state, next\_state`\*\*: the state register and its next

&#x20; value. 2 bits hold 4 states.

\- \*\*First `always` block (sequential)\*\*: `always @(posedge clk or posedge rst)`

&#x20; with `state <= next\_state`. It updates the state register at each

&#x20; rising clock edge, with an asynchronous reset to `S0`. The

&#x20; non-blocking assignment `<=` is used, as is standard for sequential

&#x20; logic.

\- \*\*Second `always` block (combinational)\*\*: `always @(\*)` that computes

&#x20; `next\_state` and `dout` from `state` and `din`. It uses \*\*blocking

&#x20; assignments `=`\*\*, which is the correct style for combinational

&#x20; logic.

\- \*\*Defaults\*\*: `next\_state = state;` and `dout = 1'b0;` at the start of

&#x20; the combinational block. This prevents latch inference and makes the

&#x20; code robust to incomplete `case` coverage (for example, if a new state

&#x20; is added in the future).

\- \*\*`case (state)`\*\*: selects the transition according to the current

&#x20; state. The `default` branch resets to `S0` (defensive; with 2 bits

&#x20; and 4 states, all values are covered, but the default is good practice).



\### The two-always-block pattern



This is the classic \*\*FSM coding template\*\* in Verilog. It separates:



\- \*\*what the FSM remembers\*\* (`state`), updated only at clock edges, in

&#x20; the sequential block;

\- \*\*what the FSM decides\*\* (`next\_state`, `dout`), purely combinational,

&#x20; in the combinational block.



The alternative style is a \*\*single-always-block\*\* FSM, where both the

state register and the output are written inside one

`always @(posedge clk)`. It is more compact but harder to read and

prone to mistakes. The two-always-block style is preferred in

industrial RTL because it is clearer, easier to debug in the waveform,

and easier to modify.



A third style (the "three-always-block" FSM) uses a third block for the

output only. This is useful when the output needs to be registered for

timing reasons. In this example, the output is combinational from the

state (which is glitch-free because `state` is synchronous), so two

blocks are enough.



\### `tb\_fsm\_101.v`



This is the testbench. It has no ports and is not intended to be

synthesized. Its purpose is to generate stimulus and record waveforms.



It contains:



1\. \*\*Clock generator\*\*:

&#x20;  ```verilog

&#x20;  always #5 clk = \~clk;

&#x20;  ```

&#x20;  This produces a square wave with a period of 10 ns (100 MHz).

&#x20;  The clock runs for the entire simulation.



2\. \*\*Initial values\*\*: `clk = 0`, `rst = 1`, `din = 0`.



3\. \*\*Waveform dump\*\*:

&#x20;  ```verilog

&#x20;  $dumpfile("tb\_fsm\_101.vcd");

&#x20;  $dumpvars(0, tb\_fsm\_101);

&#x20;  ```

&#x20;  Required for the OpenCircuitX Waveform tab.



4\. \*\*Stimulus sequence\*\*: three sequences separated by "breaks"

&#x20;  (periods of `din = 0` that reset the FSM to `S0`):



&#x20;  - \*\*"101"\*\*: should be detected once (one pulse in `dout`).

&#x20;  - \*\*"1100"\*\*: should \*\*not\*\* be detected.

&#x20;  - \*\*"10101"\*\*: should be detected \*\*twice\*\* (overlap: the last "1"

&#x20;    of the first "101" is also the first "1" of the second "101").



The testbench declares:



\- `reg clk, rst, din;` for the three inputs.

\- `wire dout;` for the output.



The testbench instantiates the design as `DUT`:



```verilog

fsm\_101 DUT (

&#x20;   .clk  (clk),

&#x20;   .rst  (rst),

&#x20;   .din  (din),

&#x20;   .dout (dout)

);

```



The simulation ends at `$finish`, which occurs at 170 ns.



\#### Timing details



The clock period is 10 ns. Posedges occur at 5, 15, 25, 35, ... ns.

`din` is changed \*\*at the middle of the low phase\*\* (i.e., at the

falling edge, t = 10, 20, 30, ... ns), so that it is stable for 5 ns

before the next rising edge. This avoids any setup-time ambiguity and

makes the waveform easy to read: at each posedge, the value of `din`

is clearly visible just before the edge.



The first posedge that sees `rst = 0` is at 15 ns (the reset is

released at 12 ns). After that, each subsequent posedge samples the

next bit of `din`.



\### `fsm\_101.ocxproj`



This is an INI-style OpenCircuitX project file. The important fields

are:



```ini

\[Language]

Primary=Verilog

VerilogStandard=2001



\[Files]

Count=2

File0=fsm\_101.v

File1=tb\_fsm\_101.v



\[Simulation]

TopEntity=tb\_fsm\_101

RunTime=200ns

TimeResolution=1ns

```



Key points:



\- `Primary=Verilog` selects the Verilog toolchain.

\- `File0` is the design file.

\- `File1` is the testbench.

\- `TopEntity=tb\_fsm\_101` tells OpenCircuitX to simulate the testbench,

&#x20; not the design module directly.

\- `RunTime=200ns` is the maximum simulation time. The testbench calls

&#x20; `$finish` at 170 ns, so the effective end is driven by `$finish`.

&#x20; `RunTime=200ns` leaves some margin beyond the 170 ns of stimulus.



\### `README.md`



This file explains the example, the files, the expected result and the

execution procedure.



\---



\## What is an FSM



A \*\*finite state machine\*\* is a circuit that:



\- has a \*\*finite number of states\*\*;

\- at each clock edge, moves from its current state to a \*\*next state\*\*,

&#x20; according to its inputs;

\- produces its \*\*output\*\* from the current state (Moore) or from the

&#x20; current state and the inputs (Mealy).



FSMs are the \*\*control units\*\* of digital systems: they decide what

happens next, when a sequence is complete, what order to execute

operations, etc. Real processors, protocols (USB, Ethernet), and video

games are full of FSMs.



\### Moore vs. Mealy



In this example we use a \*\*Moore\*\* FSM: the output depends \*\*only on

the current state\*\*. In particular:



\- `dout = 1` only when `state == S3`.

\- There is no combinational path from `din` to `dout` (the output

&#x20; changes only on clock edges, when `state` changes).



The alternative is a \*\*Mealy\*\* FSM: the output depends on \*\*both the

current state and the input\*\*. A Mealy version of this detector

typically needs \*\*fewer states\*\* (often 3 instead of 4), because the

output can be asserted in the same cycle that the last bit arrives,

rather than one cycle later. But the output can glitch, because it is

combinational from `din`.



For this detector, a Mealy FSM with 3 states `S0, S1, S2` and

transitions:



```text

S0 --1--> S1

S0 --0--> S0

S1 --0--> S2

S1 --1--> S1

S2 --1--> S0 (dout = 1, Mealy: output depends on din=1 while in S2)

S2 --0--> S0

```



is common in textbooks. It is not implemented here because the Moore

version is simpler to reason about and matches the "output = state"

model. If you want to explore the Mealy variant, the testbench is

already set up to drive the stimulus; the only change is in

`fsm\_101.v`.



\---



\## State transition table



The complete transition table of the FSM (Moore, 4 states):



| Current state | `din = 0`     | `din = 1`     | `dout` |

|---|---|---|---|

| `S0` (IDLE)   | `S0` (IDLE)   | `S1` (GOT\_1)  | 0 |

| `S1` (GOT\_1)  | `S2` (GOT\_10) | `S1` (GOT\_1)  | 0 |

| `S2` (GOT\_10) | `S0` (IDLE)   | `S3` (DETECTED) | 0 |

| `S3` (DETECTED) | `S2` (GOT\_10) | `S1` (GOT\_1) | \*\*1\*\* |



The transitions from `S3` are the \*\*overlap handling\*\*:



\- If `din = 0` in `S3`, the last two bits are "10" (`S2`), which is the

&#x20; prefix of a potential new "101". So we go to `S2`, not `S0`.

\- If `din = 1` in `S3`, the last bit is "1" (`S1`), which is a valid

&#x20; start of a new "101". So we go to `S1`.



Without overlap handling, both transitions from `S3` would go to `S0`,

and "10101" would produce only \*\*one\*\* detection instead of two.



\### Why is `S3` needed at all?



It would be tempting to detect "101" in `S2` when `din = 1` and then

reset to `S0`. That works for the first detection, but it loses the

information that the "1" just received is a valid prefix of a new

sequence. `S3` is the state that \*\*holds\*\* that information long enough

for the output to be seen (it is the "detected" state). The

transitions out of `S3` (to `S1` or `S2`) are what implement the

overlap.



\---



\## How to run the example in OpenCircuitX



1\. Start OpenCircuitX.

2\. Select \*\*Open Project\*\*.

3\. Navigate to:

&#x20;  ```text

&#x20;  C:\\verilog\\FSM\_101\\fsm\_101.ocxproj

&#x20;  ```

4\. Open the project.

5\. Open `tb\_fsm\_101.v` in the HDL Editor if it is not already active.

6\. Press \*\*F6\*\* to run the simulation.



OpenCircuitX will:



\- pass the project Verilog files to Icarus Verilog;

\- compile the FSM and the testbench;

\- run the simulation with `vvp`;

\- load the generated VCD waveform data;

\- switch to the \*\*Waveform\*\* tab.



\---



\## Expected result



The simulation runs from 0 ns to 170 ns.



| Slot | Posedge (ns) | `din` | State after posedge | `dout` |

|---:|---:|---:|---|---:|

| 0 | 5 | (rst = 1) | S0 | 0 |

| 1 | 15 | 0 | S0 | 0 |

| 2 | 25 | 1 | S1 | 0 |

| 3 | 35 | 0 | S2 | 0 |

| 4 | 45 | 1 | \*\*S3\*\* | \*\*1\*\* |

| 5 | 55 | 0 | S2 | 0 |

| 6 | 65 | 0 | S0 | 0 |

| 7 | 75 | 1 | S1 | 0 |

| 8 | 85 | 1 | S1 | 0 |

| 9 | 95 | 0 | S2 | 0 |

| 10 | 105 | 0 | S0 | 0 |

| 11 | 115 | 1 | S1 | 0 |

| 12 | 125 | 0 | S2 | 0 |

| 13 | 135 | 1 | \*\*S3\*\* | \*\*1\*\* |

| 14 | 145 | 0 | S2 | 0 |

| 15 | 155 | 1 | \*\*S3\*\* | \*\*1\*\* |

| 16 | 165 | — | S3 | 1 |



Summary of detections:



\- \*\*Slot 4 (t = 45 ns)\*\*: first "101" detected. `dout = 1` from 45 to 55 ns.

\- \*\*Slot 13 (t = 135 ns)\*\*: first "101" of the "10101" overlap test. `dout = 1` from 135 to 145 ns.

\- \*\*Slot 15 (t = 155 ns)\*\*: second "101" of the "10101" overlap test. `dout = 1` from 155 to 170 ns (end of simulation).



The "1100" test (slots 7–10) does \*\*not\*\* produce any detection:

`dout` stays at 0 throughout.



The `dout` waveform should show \*\*three pulses\*\*:



```text

dout  \_\_\_\_/----\\\_\_\_\_\_\_/----\\\_\_\_\_/----

&#x20;          ^          ^          ^

&#x20;         t=45       t=135      t=155

```



\- First pulse: \*\*"101"\*\* (the simple sequence).

\- Second and third pulses: \*\*"10101"\*\* (two overlapping "101"s).



This confirms:



1\. The FSM detects the basic "101" sequence.

2\. It does \*\*not\*\* detect "1100" (no false positives).

3\. It \*\*does\*\* detect "101" twice in "10101" (overlap handling works).



\---



\## Comparison with the previous examples



This example is the \*\*introduction of the FSM\*\* in the Verilog

series. The main differences with previous examples are:



\- \*\*Two `always` blocks\*\* in the design: one sequential (state

&#x20; register), one combinational (next-state + output).

\- \*\*`localparam` for state names\*\*: `S0`, `S1`, `S2`, `S3`.

\- \*\*The design has state\*\* (4 states) in addition to its input/output

&#x20; ports.

\- \*\*The output is Moore\*\*: `dout = (state == S3)`.

\- \*\*The testbench applies a serial sequence\*\* (bits, not buses).

\- \*\*Longer simulation\*\*: 170 ns, with multiple sequences separated by

&#x20; breaks.



| Aspect | COUNTER\_4BITS | ALU\_PARAM | ACCUMULATOR | FSM\_101 |

|---|---|---|---|---|

| Design file | `counter\_4bits.v` | `alu\_param.v` | `accumulator.v` | `fsm\_101.v` |

| Logic type | Sequential | Combinational | Sequential + arith. | \*\*Sequential + combinational (FSM)\*\* |

| Clock | yes | no | yes | \*\*yes\*\* |

| Reset | yes (async) | no | yes (async) | \*\*yes (async)\*\* |

| Enable | yes | no | yes | \*\*no\*\* |

| State | 4-bit counter | none | WIDTH-bit accumulator | \*\*2-bit state (4 states)\*\* |

| Number of `always` blocks | 1 | 1 | 1 | \*\*2\*\* |

| Inputs | clk, rst, en | a, b, op | clk, rst, en, din | \*\*clk, rst, din\*\* |

| Outputs | q\[3:0] | y, flags | acc\[W-1:0] | \*\*dout\*\* |

| New construct | `always @(posedge clk)` | `always @(\*)`, `case` | replication | \*\*Two-block pattern, Moore FSM\*\* |

| Test duration | ≈320 ns | 260 ns | 140 ns | \*\*170 ns\*\* |



A useful exercise is to compare the `dout` waveform of this example

with the QSPICE version of the same 101 detector:



\- Both should produce \*\*three pulses\*\* (one for "101", two for "10101").

\- The QSPICE version uses an external clock and a PWL source as

&#x20; stimulus; the Verilog version uses a testbench with

&#x20; `always #5 clk = \~clk;` and timed assignments.

\- The detection instants should be at the same clock edges (relative to

&#x20; the stimulus).



\---



\## Generated files



After pressing \*\*F6\*\*, Icarus Verilog creates:



```text

tb\_fsm\_101.vcd

```



in the project folder.



This file contains the recorded signal changes. OpenCircuitX reads it to

populate the Waveform tab.



The VCD file is generated automatically. It is not part of the original

project and does not need to be committed to version control.



\---



\## Why the RTL View does not show a schematic



In the current OpenCircuitX versions, the \*\*RTL View\*\* parses \*\*VHDL only\*\*.

It does not generate a schematic from Verilog source, and it does not read

Yosys synthesis output.



Therefore, for this Verilog example:



\- the \*\*HDL Editor\*\* works;

\- the \*\*Waveform Viewer\*\* works;

\- the \*\*RTL View\*\* will not show a gate-level schematic.



This is a documented limitation of OpenCircuitX, not an error in the

example. To inspect a Verilog design graphically, use an external flow such

as Yosys followed by `netlistsvg`, or use a VHDL equivalent for the RTL View.



\---



\## Troubleshooting



\### `F6` does nothing or reports that the simulator is not found



Configure the Icarus Verilog paths:



1\. Open \*\*Tools > Settings\*\*.

2\. Set `iverilog` to the path of `iverilog.exe`.

3\. Set `vvp` to the path of `vvp.exe`.

4\. Save and try again.



If you use OSS CAD Suite, both executables are in its `bin` folder.



\### Compilation error: `state` or `next\_state` not declared



Check that both are declared as `reg \[1:0]` at module level (before the

`always` blocks):



```verilog

reg \[1:0] state;

reg \[1:0] next\_state;

```



They must be `reg` because they are assigned inside `always` blocks.



\### Compilation error: `S0` not a valid constant



Check that the `localparam` declarations are inside the module body

(before the `always` blocks) and that the names match:



```verilog

localparam S0 = 2'b00;

localparam S1 = 2'b01;

localparam S2 = 2'b10;

localparam S3 = 2'b11;

```



A common mistake is to use `parameter` instead of `localparam` (which

would allow overriding from outside; not what we want here) or to

declare them inside the `always` block (not allowed).



\### The `case` has no `default` branch



The `case` does include a `default` branch that resets to `S0`. This is

defensive: with 2 bits and 4 states, all 4 values of `state` are

covered by `S0..S3`, so the `default` is never reached. But if a new

state is added (for example, 8 states with 3 bits), the `default`

branch would catch the unused values.



If you remove the `default`, the simulation will still work with the

current 4 states, but synthesis tools might emit a warning.



\### `dout` is always 0



Check that the `S3` branch in the `case` assigns `dout = 1'b1`:



```verilog

S3: begin

&#x20;   dout       = 1'b1;

&#x20;   next\_state = din ? S1 : S2;

end

```



If `dout` is not assigned in `S3`, it will stay at its default value

(0 from the top of the `always` block).



\### `dout` is always 1



Check the defaults at the top of the combinational block:



```verilog

next\_state = state;

dout       = 1'b0;

```



If `dout` is not reset to 0 at the top, it will keep its previous

value, and once it goes to 1 it will stay there.



\### `dout` does not pulse when "101" is applied



Check the transitions:



\- From `S0` with `din=1`, go to `S1`.

\- From `S1` with `din=0`, go to `S2`.

\- From `S2` with `din=1`, go to `S3` (where `dout=1`).

\- From `S3` with `din=0`, go to `S2` (overlap).

\- From `S3` with `din=1`, go to `S1` (overlap).



If any of these is wrong, the FSM will not reach `S3` at the right

time.



\### The overlap test does not detect twice



Check that the transitions from `S3` are:



```verilog

next\_state = din ? S1 : S2;

```



If the transitions from `S3` go to `S0` instead (no overlap), then

"10101" will only detect once (the second "101" starts in the middle of

the first one and cannot be detected because the FSM has returned to

`S0`).



\### The simulation ends at 170 ns, not 200 ns



That is expected. The testbench calls `$finish` after the stimulus

sequence (the last `#20` in the `initial` block is at 170 ns, followed

by `$finish`). The `RunTime=200ns` in the project file is only the

maximum allowed time; the effective end is driven by `$finish`.



\---



\## Optional: command-line verification



If Icarus Verilog is available on your `PATH`, you can also verify the

example outside OpenCircuitX:



```bat

cd C:\\verilog\\FSM\_101

iverilog -g2012 -o fsm\_101\_sim.vvp fsm\_101.v tb\_fsm\_101.v

vvp fsm\_101\_sim.vvp

```



This should produce `tb\_fsm\_101.vcd` in the same folder.



\---



\## Summary



This example demonstrates the complete Verilog simulation flow in

OpenCircuitX, and it is the first example with a \*\*finite state

machine\*\*:



```text

fsm\_101.v  +  tb\_fsm\_101.v

&#x20;       │

&#x20;       ▼

&#x20;  Icarus Verilog

&#x20;       │

&#x20;       ▼

&#x20;  tb\_fsm\_101.vcd

&#x20;       │

&#x20;       ▼

&#x20;OpenCircuitX Waveform tab

```



Expected result: `dout` pulses for one clock cycle each time the

sequence "101" is completed on `din`. The testbench exercises three

sequences:



\- "101" → one pulse at t = 45 ns;

\- "1100" → no pulse;

\- "10101" → two pulses at t = 135 ns and t = 155 ns (overlap).



The FSM uses the two-always-block pattern, `localparam` for the state

names, and Moore output (`dout = 1` only when `state == S3`).

