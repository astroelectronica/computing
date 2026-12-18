`timescale 1ns / 1ps

// Two-input NOR gate (negated OR).
// y is high only when both a and b are low.
module nor_gate (
    input  wire a,
    input  wire b,
    output wire y
);

    assign y = ~(a | b);

endmodule
