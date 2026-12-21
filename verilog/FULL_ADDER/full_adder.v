`timescale 1ns / 1ps

// Full-adder: adds three 1-bit inputs (a, b, carry-in).
//   sum  = a XOR b XOR cin
//   cout = majority(a, b, cin)
//
// Built structurally from two half-adders and an OR gate:
//   HA1: s1 = a ^ b,   c1 = a & b
//   HA2: sum = s1 ^ cin, c2 = s1 & cin
//   OR:  cout = c1 | c2
module full_adder (
    input  wire a,
    input  wire b,
    input  wire cin,
    output wire sum,
    output wire cout
);

    // Internal wires for the two half-adders
    wire s1;   // XOR of a and b
    wire c1;   // carry from HA1
    wire c2;   // carry from HA2

    // Half-adder 1
    assign s1 = a ^ b;
    assign c1 = a & b;

    // Half-adder 2
    assign sum = s1 ^ cin;
    assign c2  = s1 & cin;

    // OR gate for the carry-out
    assign cout = c1 | c2;

endmodule
