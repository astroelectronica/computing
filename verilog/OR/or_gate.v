`timescale 1ns / 1ps

// Two-input OR gate.
// y is high when at least one of a or b is high.
module or_gate (
    input  wire a,
    input  wire b,
    output wire y
);

    assign y = a | b;

endmodule

