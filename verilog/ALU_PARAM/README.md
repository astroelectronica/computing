\# OpenCircuitX Verilog Example: Parameterizable N-Bit ALU



\## Overview



This is a complete OpenCircuitX example that demonstrates:



\- writing a \*\*combinational block with multiple operations\*\* using

&#x20; `always @(\*)` and `case`;

\- using \*\*`localparam`\*\* for named operation codes;

\- using \*\*`parameter`\*\* to make the ALU width-independent;

\- producing \*\*five outputs\*\*: `y`, `zero`, `carry`, `overflow`, `sign`;

\- computing \*\*unsigned and signed flags\*\* correctly for SUM and SUB;

\- writing a Verilog testbench for Icarus Verilog;

\- generating a VCD waveform file;

\- running the simulation from OpenCircuitX with \*\*F6\*\*;

\- inspecting the result in the \*\*Waveform\*\* tab.



The design is a \*\*parameterizable N-bit ALU\*\*:



```text

op = 2'b00 : SUM  ->  y = a + b        (carry = unsigned carry-out)

op = 2'b01 : SUB  ->  y = a - b        (carry = borrow)

op = 2'b10 : AND  ->  y = a \& b        (carry = 0)

op = 2'b11 : OR   ->  y = a | b        (carry = 0)

```



The output flags are:



| Flag | Meaning |

|---|---|

| `zero` | `1` if `y == 0`, `0` otherwise |

| `carry` | For SUM: unsigned carry-out. For SUB: borrow (`1` if `a < b`, unsigned). For AND/OR: `0` |

| `overflow` | Signed overflow. For SUM: result outside signed range. For SUB: same. For AND/OR: `0` |

| `sign` | `y\[WIDTH-1]` (the MSB of `y`, which is the sign bit in signed interpretation) |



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

ALU\_PARAM\\

├── alu\_param.v          Design module (parameterizable)

├── tb\_alu\_param.v       Testbench (4-bit instance)

├── alu\_param.ocxproj    OpenCircuitX project file

└── README.md            This file

```



The `.ocxproj` file tells OpenCircuitX:



\- which language is used;

\- which files belong to the project;

\- which file is the simulation top level;

\- how long the simulation should run.



\*\*Open the project through `alu\_param.ocxproj`.\*\* Do not open the `.v`

files on their own, because the project file defines the relationship

between the design and the testbench.



\---



\## Architecture of each file



\### `alu\_param.v`



This is the design under test. It is a \*\*single module with a

parameter\*\* and \*\*five outputs\*\*:



```verilog

module alu\_param #(

&#x20;   parameter WIDTH = 4

)(

&#x20;   input  wire \[WIDTH-1:0] a,

&#x20;   input  wire \[WIDTH-1:0] b,

&#x20;   input  wire \[1:0]       op,

&#x20;   output reg  \[WIDTH-1:0] y,

&#x20;   output reg              zero,

&#x20;   output reg              carry,

&#x20;   output reg              overflow,

&#x20;   output wire             sign

);

&#x20;   localparam OP\_SUM = 2'b00;

&#x20;   localparam OP\_SUB = 2'b01;

&#x20;   localparam OP\_AND = 2'b10;

&#x20;   localparam OP\_OR  = 2'b11;



&#x20;   reg \[WIDTH:0] temp;



&#x20;   always @(\*) begin

&#x20;       y        = {WIDTH{1'b0}};

&#x20;       carry    = 1'b0;

&#x20;       overflow = 1'b0;

&#x20;       temp     = {(WIDTH+1){1'b0}};



&#x20;       case (op)

&#x20;           OP\_SUM: begin

&#x20;               {carry, y} = {1'b0, a} + {1'b0, b};

&#x20;               temp       = {a\[WIDTH-1], a} + {b\[WIDTH-1], b};

&#x20;               overflow   = temp\[WIDTH] ^ temp\[WIDTH-1];

&#x20;           end

&#x20;           OP\_SUB: begin

&#x20;               {carry, y} = {1'b0, a} - {1'b0, b};

&#x20;               temp       = {a\[WIDTH-1], a} - {b\[WIDTH-1], b};

&#x20;               overflow   = temp\[WIDTH] ^ temp\[WIDTH-1];

&#x20;           end

&#x20;           OP\_AND: begin

&#x20;               y = a \& b;

&#x20;           end

&#x20;           OP\_OR: begin

&#x20;               y = a | b;

&#x20;           end

&#x20;       endcase



&#x20;       zero = (y == {WIDTH{1'b0}});

&#x20;   end



&#x20;   assign sign = y\[WIDTH-1];

endmodule

```



Key points:



\- \*\*`parameter WIDTH = 4`\*\*: declares a parameter with a default value

&#x20; of 4. The ALU works at any width (4, 8, 16, 32, ...).

\- \*\*`localparam OP\_SUM = 2'b00;` etc.\*\*: named constants for the

&#x20; operation codes. Unlike `parameter`, `localparam` \*\*cannot\*\* be

&#x20; overridden at instantiation, which is the correct choice here because

&#x20; the operation codes are fixed by the design.

\- \*\*`always @(\*)`\*\*: combinational block. The asterisk means "sensitive

&#x20; to any signal that is read inside the block". It is the standard

&#x20; pattern for purely combinational logic. Unlike `always @(posedge clk)`

&#x20; (used in the counter and accumulator), there is no clock and no

&#x20; state: the outputs are a pure function of the current inputs.

\- \*\*Safe defaults\*\*: at the top of the `always` block, all outputs are

&#x20; assigned default values. This is essential for two reasons:

&#x20; (a) it prevents the synthesis tool from inferring \*\*latches\*\* when

&#x20; some branch of the `case` doesn't assign a particular signal;

&#x20; (b) it makes the code exhaustive even if a new `op` value is added

&#x20; in the future.

\- \*\*`case (op)`\*\*: selects the operation. Verilog's `case` is

&#x20; equivalent to a multiplexer whose select input is `op`.

\- \*\*`{carry, y} = {1'b0, a} + {1'b0, b};`\*\*: the unsigned addition.

&#x20; Both operands are extended to WIDTH+1 bits with a leading zero, and

&#x20; the WIDTH+1-bit result is split into the carry bit (MSB) and the

&#x20; WIDTH-bit `y`. This is the same idiom used in `adder\_param.v`, but

&#x20; here the carry is captured as a flag instead of being output

&#x20; separately.

\- \*\*`{carry, y} = {1'b0, a} - {1'b0, b};`\*\*: the unsigned subtraction.

&#x20; The borrow is the MSB of the WIDTH+1-bit result: it is `1` when

&#x20; `a < b` (unsigned), `0` otherwise. It is stored in the `carry` flag,

&#x20; which acts as "borrow" for subtraction.

\- \*\*`temp = {a\[WIDTH-1], a} + {b\[WIDTH-1], b};`\*\*: the sign-extended

&#x20; addition for overflow detection. The sign bit `a\[WIDTH-1]` is

&#x20; duplicated at position `WIDTH`, and the same for `b`. The addition

&#x20; produces a WIDTH+1-bit result. The top two bits of `temp`

&#x20; (`temp\[WIDTH]` and `temp\[WIDTH-1]`) are the sign bit of the extended

&#x20; result and the sign bit of the WIDTH-bit result, respectively.

\- \*\*`overflow = temp\[WIDTH] ^ temp\[WIDTH-1];`\*\*: signed overflow is

&#x20; set when the sign bit of the extended result differs from the sign

&#x20; bit of the WIDTH-bit result. This is the classic

&#x20; `C\_n XOR C\_{n+1}` formula expressed through sign extension.

\- \*\*`zero = (y == {WIDTH{1'b0}});`\*\*: computed \*\*after\*\* the `case`

&#x20; statement, because `y` has its final value only after the `case`.

\- \*\*`assign sign = y\[WIDTH-1];`\*\*: outside the `always` block, because

&#x20; it is a simple continuous assignment from `y`. It could also be

&#x20; inside the `always` block; the `assign` form is slightly more

&#x20; readable because it is obviously just a bit select.



\### `tb\_alu\_param.v`



This is the testbench. It has no ports and is not intended to be

synthesized. Its purpose is to generate stimulus and record waveforms.



It contains:



1\. \*\*Initial values\*\*: `a = 0`, `b = 0`, `op = 2'b00`.



2\. \*\*Waveform dump\*\*:

&#x20;  ```verilog

&#x20;  $dumpfile("tb\_alu\_param.vcd");

&#x20;  $dumpvars(0, tb\_alu\_param);

&#x20;  ```

&#x20;  Required for the OpenCircuitX Waveform tab.



3\. \*\*Stimulus sequence\*\*: \*\*thirteen slots of 20 ns each\*\* (total

&#x20;  260 ns). The slots are grouped by operation:



&#x20;  - Slots 0–4: SUM (five cases, from 0+0 to 15+1).

&#x20;  - Slots 5–8: SUB (four cases, including borrow and overflow).

&#x20;  - Slots 9–10: AND (two cases).

&#x20;  - Slots 11–12: OR (two cases).



The testbench declares:



\- `reg \[3:0] a, b;` — two 4-bit operand buses.

\- `reg \[1:0] op;` — 2-bit operation code.

\- `wire \[3:0] y;` — 4-bit result.

\- `wire zero, carry, overflow, sign;` — four 1-bit flags.



The testbench instantiates the design as `DUT`:



```verilog

alu\_param #(.WIDTH(4)) DUT (

&#x20;   .a        (a),

&#x20;   .b        (b),

&#x20;   .op       (op),

&#x20;   .y        (y),

&#x20;   .zero     (zero),

&#x20;   .carry    (carry),

&#x20;   .overflow (overflow),

&#x20;   .sign     (sign)

);

```



The simulation ends at `$finish`, which occurs at 260 ns.



\#### Why these specific cases?



The SUM cases were chosen to exercise every combination of carry and

overflow:



| Slot | `a` | `b` | `y` | `carry` | `overflow` | What it exercises |

|---:|---:|---:|---:|---:|---:|---|

| 0 | 0 | 0 | 0 | 0 | 0 | Baseline, zero flag |

| 1 | 3 | 5 | 8 | 0 | 1 | Signed overflow (+3 + +5 = +8) |

| 2 | 9 | 8 | 1 | 1 | 1 | Unsigned carry AND signed overflow |

| 3 | 15 | 15 | 14 | 1 | 0 | Unsigned carry WITHOUT signed overflow |

| 4 | 15 | 1 | 0 | 1 | 0 | Unsigned carry with zero result |



The SUB cases exercise the borrow and the signed overflow separately:



| Slot | `a` | `b` | `y` | `carry` (borrow) | `overflow` | What it exercises |

|---:|---:|---:|---:|---:|---:|---|

| 5 | 10 | 3 | 7 | 0 | 0 | Normal subtraction |

| 6 | 1 | 2 | 15 | 1 | 0 | Borrow WITHOUT signed overflow |

| 7 | 7 | 7 | 0 | 0 | 0 | Zero result |

| 8 | 7 | 15 | 8 | 1 | 1 | Borrow AND signed overflow |



The AND and OR cases are there to confirm that the flags return to

their default `0` for logic operations.



\### `alu\_param.ocxproj`



This is an INI-style OpenCircuitX project file. The important fields

are:



```ini

\[Language]

Primary=Verilog

VerilogStandard=2001



\[Files]

Count=2

File0=alu\_param.v

File1=tb\_alu\_param.v



\[Simulation]

TopEntity=tb\_alu\_param

RunTime=300ns

TimeResolution=1ns

```



Key points:



\- `Primary=Verilog` selects the Verilog toolchain.

\- `File0` is the design file.

\- `File1` is the testbench.

\- `TopEntity=tb\_alu\_param` tells OpenCircuitX to simulate the

&#x20; testbench, not the design module directly.

\- `RunTime=300ns` is the maximum simulation time. The testbench calls

&#x20; `$finish` at 260 ns, so the effective end is driven by `$finish`.

&#x20; `RunTime=300ns` leaves margin beyond the 260 ns of stimulus.



\### `README.md`



This file explains the example, the files, the expected result and the

execution procedure.



\---



\## How the ALU works



The ALU computes a 4-bit (or WIDTH-bit) result `y` and four flags from

the two operands `a` and `b` and the operation code `op`.



\### Truth table



| `op` | Operation | `y` | `carry` | `overflow` | `sign` | `zero` |

|---:|---|---|---|---|---|---|

| `00` | SUM | `a + b` | unsigned carry | signed overflow | `y\[W-1]` | `y == 0` |

| `01` | SUB | `a - b` | borrow (`a < b`) | signed overflow | `y\[W-1]` | `y == 0` |

| `10` | AND | `a \& b` | `0` | `0` | `y\[W-1]` | `y == 0` |

| `11` | OR  | `a \\| b` | `0` | `0` | `y\[W-1]` | `y == 0` |



\### Carry vs. overflow: why two different flags?



This is the most important concept in the ALU, and one that is easy to

confuse. `carry` and `overflow` answer \*\*two different questions\*\*:



\- \*\*`carry`\*\* (unsigned): "Has the result crossed the unsigned range

&#x20; boundary?" For SUM, it is the bit that "falls out" of the MSB. For

&#x20; SUB, it is the borrow. This flag makes sense when the operands are

&#x20; \*\*unsigned\*\*.

\- \*\*`overflow`\*\* (signed): "Has the result crossed the signed range

&#x20; boundary?" For SUM, it is set when two operands of the same sign

&#x20; produce a result of the opposite sign. For SUB, when two operands of

&#x20; different sign produce a result of the sign of the subtrahend. This

&#x20; flag makes sense when the operands are \*\*signed (two's complement)\*\*.



They can be set independently:



\- `carry = 0, overflow = 0`: result fits in both ranges (slot 0).

\- `carry = 0, overflow = 1`: signed overflow without unsigned carry

&#x20; (slot 1: `3 + 5 = 8` fits in unsigned 4-bit, but overflows signed

&#x20; 4-bit because `+8 > +7`).

\- `carry = 1, overflow = 1`: both boundaries crossed (slot 2:

&#x20; `9 + 8 = 17` overflows both unsigned and signed).

\- `carry = 1, overflow = 0`: unsigned carry without signed overflow

&#x20; (slot 3: `15 + 15 = 30` exceeds unsigned 15, but `-1 + -1 = -2` fits

&#x20; in signed 4-bit).



This is why a real processor ALU has \*\*separate\*\* flags: the condition

codes (`C`, `V`, `Z`, `N`) are read by the control logic to decide

branches (`BLO`, `BLT`, `BEQ`, etc.), and each flag answers a specific

question.



\### Sign flag



The `sign` flag is simply `y\[WIDTH-1]`, the MSB of the result. In

signed interpretation, this is the sign bit (`0` = positive,

`1` = negative). It is set for \*\*every\*\* operation, including AND and

OR, because any WIDTH-bit value can be interpreted as signed. For

example, `AND` of two values whose MSB is 1 produces a result whose

MSB is 1, and the flag reflects that.



\### Zero flag



The `zero` flag is `1` when `y == 0`, regardless of the operation. It

is set by `ADD`/`SUB` when the result is zero, but also by `AND`/`OR`

when the result is zero (for example, `a = 0, b = 0` with `OP\_OR`

gives `y = 0` and `zero = 1`).



\### Behavioral vs. structural



Like the `adder\_param` example, the ALU is written \*\*behaviorally\*\*:

the operations are described with `+`, `-`, `\&`, `|`, and the tool is

responsible for the internal structure. There is no `generate` loop and

no explicit gate instantiation. This is the standard style for RTL

design: describe what the circuit does, not how it is built.



\### `localparam` vs. `parameter`



The example uses both:



\- \*\*`WIDTH`\*\* is a `parameter`: it \*\*can\*\* be overridden at

&#x20; instantiation (`#(.WIDTH(8))`) and is used to size the ports.

\- \*\*`OP\_SUM`, `OP\_SUB`, `OP\_AND`, `OP\_OR`\*\* are `localparam`: they

&#x20; \*\*cannot\*\* be overridden. They are internal constants of the design.

&#x20; This is the correct choice because the operation codes are fixed and

&#x20; should not be changeable from outside the module.



If you want to allow a user to remap the operation codes, you would use

`parameter` instead of `localparam`. In practice, `localparam` is

almost always the right choice for internal constants, and `parameter`

is reserved for truly external configuration.



\---



\## How to run the example in OpenCircuitX



1\. Start OpenCircuitX.

2\. Select \*\*Open Project\*\*.

3\. Navigate to:

&#x20;  ```text

&#x20;  C:\\verilog\\ALU\_PARAM\\alu\_param.ocxproj

&#x20;  ```

4\. Open the project.

5\. Open `tb\_alu\_param.v` in the HDL Editor if it is not already active.

6\. Press \*\*F6\*\* to run the simulation.



OpenCircuitX will:



\- pass the project Verilog files to Icarus Verilog;

\- compile the parameterized ALU and the testbench;

\- run the simulation with `vvp`;

\- load the generated VCD waveform data;

\- switch to the \*\*Waveform\*\* tab.



\---



\## Expected result



The simulation runs from 0 ns to 260 ns.



| Slot | Time (ns) | `op` | `a` | `b` | `y` (bin) | `y` (dec) | `carry` | `overflow` | `zero` | `sign` |

|---:|---:|---|---:|---:|---|---:|---:|---:|---:|---:|

| 0 | 0 – 20 | SUM | 0 | 0 | 0000 | 0 | 0 | 0 | \*\*1\*\* | 0 |

| 1 | 20 – 40 | SUM | 3 | 5 | 1000 | 8 | 0 | \*\*1\*\* | 0 | 1 |

| 2 | 40 – 60 | SUM | 9 | 8 | 0001 | 1 | \*\*1\*\* | \*\*1\*\* | 0 | 0 |

| 3 | 60 – 80 | SUM | 15 | 15 | 1110 | 14 | \*\*1\*\* | 0 | 0 | 1 |

| 4 | 80 – 100 | SUM | 15 | 1 | 0000 | 0 | \*\*1\*\* | 0 | \*\*1\*\* | 0 |

| 5 | 100 – 120 | SUB | 10 | 3 | 0111 | 7 | 0 | 0 | 0 | 0 |

| 6 | 120 – 140 | SUB | 1 | 2 | 1111 | 15 | \*\*1\*\* | 0 | 0 | 1 |

| 7 | 140 – 160 | SUB | 7 | 7 | 0000 | 0 | 0 | 0 | \*\*1\*\* | 0 |

| 8 | 160 – 180 | SUB | 7 | 15 | 1000 | 8 | \*\*1\*\* | \*\*1\*\* | 0 | 1 |

| 9 | 180 – 200 | AND | 1100 | 1010 | 1000 | 8 | 0 | 0 | 0 | 1 |

| 10 | 200 – 220 | AND | 1111 | 0101 | 0101 | 5 | 0 | 0 | 0 | 0 |

| 11 | 220 – 240 | OR | 1100 | 1010 | 1110 | 14 | 0 | 0 | 0 | 1 |

| 12 | 240 – 260 | OR | 0000 | 0000 | 0000 | 0 | 0 | 0 | \*\*1\*\* | 0 |



The important observations are:



\- \*\*Slot 1 (SUM 3+5)\*\*: `carry = 0` (no unsigned overflow, `8 ≤ 15`)

&#x20; but `overflow = 1` (signed overflow, `+3 + +5 = +8 > +7`). This is

&#x20; the classic case where the two flags disagree.

\- \*\*Slot 2 (SUM 9+8)\*\*: `carry = 1` AND `overflow = 1`. Both unsigned

&#x20; and signed boundaries are crossed.

\- \*\*Slot 3 (SUM 15+15)\*\*: `carry = 1` but `overflow = 0`. Unsigned

&#x20; carry without signed overflow (`-1 + -1 = -2`, fits in signed).

\- \*\*Slot 6 (SUB 1-2)\*\*: `carry = 1` (borrow, since `1 < 2`), but

&#x20; `overflow = 0` (`+1 - +2 = -1`, fits in signed).

\- \*\*Slot 8 (SUB 7-15)\*\*: `carry = 1` AND `overflow = 1` (borrow AND

&#x20; signed overflow: `+7 - (-1) = +8 > +7`).

\- \*\*Slots 9–12 (AND/OR)\*\*: `carry = 0` and `overflow = 0` always. The

&#x20; `zero` and `sign` flags are set according to the result.



In the Waveform tab, add or inspect these signals:



```text

a

b

op

y

zero

carry

overflow

sign

```



Because `a`, `b` and `y` are 4-bit buses, the waveform viewer will show

them either as a 4-bit value or expanded into bits. The flags are 1-bit

signals and will show as single traces.



\---



\## Comparison with the previous examples



This example is the \*\*integration\*\* of several ideas from previous

examples:



\- The \*\*multi-bit buses\*\* and the \*\*`parameter`\*\* come from

&#x20; `adder\_param`.

\- The \*\*`always` block\*\* comes from `counter\_4bits` and `accumulator`,

&#x20; but here it is \*\*combinational\*\* (`always @(\*)`) instead of clocked.

\- The \*\*flag logic\*\* (`zero`, `carry`, `overflow`, `sign`) is new in

&#x20; this repo, but the same concepts were explored earlier in the QSPICE

&#x20; examples (ALU with flags).



| Aspect | ADDER\_PARAM | COUNTER\_4BITS | ACCUMULATOR | ALU\_PARAM |

|---|---|---|---|---|

| Design file | `adder\_param.v` | `counter\_4bits.v` | `accumulator.v` | `alu\_param.v` |

| Logic type | Combinational | Sequential | Sequential + comb. | \*\*Combinational\*\* |

| Parameter | `WIDTH` | none | `WIDTH` | `WIDTH` |

| Clock | no | yes | yes | \*\*no\*\* |

| Reset | no | yes (async) | yes (async) | \*\*no\*\* |

| Enable | no | yes | yes | \*\*no\*\* |

| Inputs | `a`, `b`, `cin` | `clk`, `rst`, `en` | `clk`, `rst`, `en`, `din` | `a`, `b`, `op\[1:0]` |

| Outputs | `sum`, `cout` | `q\[3:0]` | `acc\[W-1:0]` | `y`, `zero`, `carry`, `overflow`, `sign` |

| New construct | `parameter` | `always @(posedge clk)` | replication | \*\*`always @(\*)`, `case`, `localparam`\*\* |

| Test slots | 7 | many | 14 | 13 |

| Duration | 140 ns | ≈320 ns | 140 ns | 260 ns |



A useful exercise is to compare the `carry` and `overflow` flags of this

ALU with the ones you obtained in the QSPICE ALU example:



\- Both should agree on every `(a, b, op)` combination.

\- The Verilog `carry` corresponds to the QSPICE `carry`.

\- The Verilog `overflow` corresponds to the QSPICE `overflow`.

\- The Verilog `sign` corresponds to the QSPICE `sign = y\[W-1]`.

\- The Verilog `zero` corresponds to the QSPICE `zero = (y == 0)`.



If the Verilog and QSPICE versions give the same results for the same

inputs, the two ALUs are functionally equivalent. This is a useful

sanity check when moving between the two tools.



\---



\## Generated files



After pressing \*\*F6\*\*, Icarus Verilog creates:



```text

tb\_alu\_param.vcd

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



\### Compilation error: `OP\_SUM` not a valid constant



Check that the `localparam` declarations are \*\*before\*\* the `always`

block and that the names match exactly:



```verilog

localparam OP\_SUM = 2'b00;

localparam OP\_SUB = 2'b01;

localparam OP\_AND = 2'b10;

localparam OP\_OR  = 2'b11;

```



A common mistake is to use `parameter` instead of `localparam` (which

would allow overriding from outside, which is not what we want here) or

to declare them inside the `always` block (which is not allowed).



\### Compilation error: `temp` is not declared



The temporary register `temp` is declared inside the module body,

between the port list and the `always` block:



```verilog

reg \[WIDTH:0] temp;

```



Its width is `WIDTH+1` bits, which is what the sign-extension needs.

Do not confuse it with a local variable inside the `always` block

(Verilog-2001 does not allow that; use a module-level `reg`).



\### The `zero` flag is always 0



Check that the `zero` assignment is \*\*after\*\* the `case` statement:



```verilog

case (op)

&#x20;   ...

endcase



zero = (y == {WIDTH{1'b0}});

```



If `zero` is assigned before the `case`, it will be computed from the

default value of `y` (which is 0), so `zero` would always be 1. The

value of `y` is only final after the `case` has executed.



\### The `zero` flag is always 1



Check the same thing: `zero` must be computed after `y` has its final

value. If `y` is always 0, check that the `case` is actually updating

`y` for each operation.



\### `carry` is always 0



Check that the SUM and SUB branches assign both `carry` and `y`:



```verilog

{carry, y} = {1'b0, a} + {1'b0, b};

{carry, y} = {1'b0, a} - {1'b0, b};

```



The concatenation `{carry, y}` is a WIDTH+1-bit target. If you write

`carry = ...` and `y = ...` separately, you must extend the operands

yourself with `{1'b0, a}` and `{1'b0, b}`; otherwise Verilog will

compute the addition at WIDTH bits and the carry will be lost.



\### `overflow` is always 0



Check that the SUM and SUB branches include the sign-extension and the

overflow formula:



```verilog

temp     = {a\[WIDTH-1], a} + {b\[WIDTH-1], b};

overflow = temp\[WIDTH] ^ temp\[WIDTH-1];

```



The sign-extension is essential: without it, `temp` is just `a + b`

extended to WIDTH+1 bits, which is the unsigned sum, not the

sign-extended sum. The XOR of the top two bits detects the signed

overflow.



\### `sign` is always 0



Check that the `assign` is at module level, \*\*outside\*\* the `always`

block:



```verilog

assign sign = y\[WIDTH-1];

```



If you put `sign = y\[WIDTH-1]` inside the `always` block, it would be

assigned a value, but since `sign` is declared as `output wire`

(not `reg`), that would be a compilation error. You could declare

`sign` as `output reg` and assign it inside the `always` block after

`y`, but the `assign` form is simpler.



\### `op` is not recognized



Make sure the `case` labels use the same width as `op`:



```verilog

case (op)

&#x20;   OP\_SUM: ...

```



where `OP\_SUM = 2'b00` (2 bits). If you write `2'b00` directly instead

of the `localparam`, it works too, but the `localparam` form is more

readable and maintainable.



\### The `case` has no `default` branch



The `case` statement does not have a `default` branch. This is

intentional: the `op` is 2 bits, and all four values (`00`, `01`, `10`,

`11`) are covered by the four branches. If you add a fifth operation

in the future, you will need to widen `op` to 3 bits and add the new

branch and a `default` branch to handle unused values.



If you want to be safe against an invalid `op` value (for example,

during a transient or in simulation with an uninitialized `op`), you

can add a `default` branch that leaves the outputs at their default

values:



```verilog

case (op)

&#x20;   OP\_SUM: ...

&#x20;   OP\_SUB: ...

&#x20;   OP\_AND: ...

&#x20;   OP\_OR:  ...

&#x20;   default: ; // outputs remain at defaults

endcase

```



In this example the `default` is omitted because the `op` is always

initialized in the testbench and all four values are covered.



\### The simulation ends at 260 ns, not 300 ns



That is expected. The testbench calls `$finish` after the thirteen

stimulus slots (13 × 20 ns = 260 ns). The `RunTime=300ns` in the

project file is only the maximum allowed time; the effective end is

driven by `$finish`.



\---



\## Optional: command-line verification



If Icarus Verilog is available on your `PATH`, you can also verify the

example outside OpenCircuitX:



```bat

cd C:\\verilog\\ALU\_PARAM

iverilog -g2012 -o alu\_param\_sim.vvp alu\_param.v tb\_alu\_param.v

vvp alu\_param\_sim.vvp

```



This should produce `tb\_alu\_param.vcd` in the same folder.



\---



\## Summary



This example demonstrates the complete Verilog simulation flow in

OpenCircuitX, and it is the first example that combines \*\*multiple

operations selected by a control input\*\* with \*\*state flags\*\*:



```text

alu\_param.v  +  tb\_alu\_param.v

&#x20;       │

&#x20;       ▼

&#x20;  Icarus Verilog

&#x20;       │

&#x20;       ▼

&#x20;  tb\_alu\_param.vcd

&#x20;       │

&#x20;       ▼

&#x20;OpenCircuitX Waveform tab

```



Expected result: for each `(a, b, op)` combination, `y` is the result

of the selected operation, and `zero`, `carry`, `overflow`, `sign` are

the corresponding flags. The example exercises every interesting

combination of carry and overflow for SUM and SUB, and confirms that

the flags are set to `0` for logic operations.

