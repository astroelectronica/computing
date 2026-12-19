`timescale 1ns / 1ps

// 4-bit up counter with asynchronous reset and enable.
//   - On rst = 1, q is cleared to 4'b0000 (asynchronous).
//   - On posedge clk, if en = 1, q increments by 1 (modulo 16).
//   - If en = 0, q holds its value.
module counter_4bits (
    input  wire       clk,
    input  wire       rst,
    input  wire       en,
    output reg  [3:0] q
);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            q <= 4'b0000;
        end else if (en) begin
            q <= q + 4'd1;
        end
    end

endmodule