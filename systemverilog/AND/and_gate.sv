`timescale 1ns / 1ps

// Two-input AND gate in SystemVerilog.
// y is high only when both a and b are high.
//
// SystemVerilog notes:
//   - 'logic' replaces 'wire' and 'reg'. It can be driven by
//     continuous assignments, always_comb blocks, or procedural code.
//   - The rest of the syntax is identical to Verilog-2001.
module and_gate (
    input  logic a,
    input  logic b,
    output logic y
);

    assign y = a & b;

endmodule