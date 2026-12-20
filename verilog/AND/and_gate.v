`timescale 1ns / 1ps

// Two-input AND gate.
// y is high only when both a and b are high.
module and_gate (
    input  wire a,
    input  wire b,
    output wire y
);

    assign y = a & b;

endmodule

