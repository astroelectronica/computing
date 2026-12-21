`timescale 1ns / 1ps

// Two-input NAND gate.
// y is low only when both a and b are high.
module nand_gate (
    input  wire a,
    input  wire b,
    output wire y
);

    assign y = ~(a & b);

endmodule

