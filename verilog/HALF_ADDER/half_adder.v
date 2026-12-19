`timescale 1ns / 1ps

// Half-adder: adds two 1-bit inputs.
//   sum   = a XOR b  (sum bit)
//   carry = a AND b  (carry-out bit)
module half_adder (
    input  wire a,
    input  wire b,
    output wire sum,
    output wire carry
);

    assign sum   = a ^ b;
    assign carry = a & b;

endmodule