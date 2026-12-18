`timescale 1ns / 1ps

// Two-input XNOR gate (negated XOR).
// y is high when the two inputs are equal.
module xnor_gate (
    input  wire a,
    input  wire b,
    output wire y
);

    assign y = ~(a ^ b);

endmodule
