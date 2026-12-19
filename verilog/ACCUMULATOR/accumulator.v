`timescale 1ns / 1ps

// Parameterizable N-bit accumulator.
// On each rising clock edge, if en = 1, acc <= acc + din.
// On rst = 1 (asynchronous), acc is cleared to 0.
// If en = 0, acc holds its previous value.
module accumulator #(
    parameter WIDTH = 8
)(
    input  wire             clk,
    input  wire             rst,
    input  wire             en,
    input  wire [WIDTH-1:0] din,
    output reg  [WIDTH-1:0] acc
);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            acc <= {WIDTH{1'b0}};
        end else if (en) begin
            acc <= acc + din;
        end
    end

endmodule