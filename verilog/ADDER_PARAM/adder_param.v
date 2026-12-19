`timescale 1ns / 1ps

// Parameterizable N-bit adder.
//   - WIDTH selects the bit-width of the operands and the sum.
//   - cout is the final carry-out bit.
//   - The result {cout, sum} is WIDTH+1 bits wide and holds a + b + cin.
module adder_param #(
    parameter WIDTH = 8
)(
    input  wire [WIDTH-1:0] a,
    input  wire [WIDTH-1:0] b,
    input  wire             cin,
    output wire [WIDTH-1:0] sum,
    output wire             cout
);

    // Verilog's context-determined width rule makes this work at any WIDTH:
    // the LHS is WIDTH+1 bits, so a, b and cin are extended to WIDTH+1 bits
    // before the addition, and the carry-out is not lost.
    assign {cout, sum} = a + b + cin;

endmodule