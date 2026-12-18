`timescale 1ns / 1ps

// Two-input XOR gate.
// y is high when the two inputs are different.
module xor_gate (
    input  wire a,
    input  wire b,
    output wire y
);

    assign y = a ^ b;

endmodule
