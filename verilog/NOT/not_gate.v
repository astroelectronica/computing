`timescale 1ns / 1ps

// Single-input NOT gate (inverter).
// y is the complement of a.
module not_gate (
    input  wire a,
    output wire y
);

    assign y = ~a;

endmodule

