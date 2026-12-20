`timescale 1ns / 1ps

module tb_alu_param;

    reg  [3:0] a;
    reg  [3:0] b;
    reg  [1:0] op;
    wire [3:0] y;
    wire       zero;
    wire       carry;
    wire       overflow;
    wire       sign;

    // ALU instance with WIDTH = 4
    alu_param #(.WIDTH(4)) DUT (
        .a        (a),
        .b        (b),
        .op       (op),
        .y        (y),
        .zero     (zero),
        .carry    (carry),
        .overflow (overflow),
        .sign     (sign)
    );

    // Initial values
    initial begin
        a  = 4'd0;
        b  = 4'd0;
        op = 2'b00;
    end

    // Icarus Verilog requires the testbench to request a VCD file.
    // OpenCircuitX uses this file to populate the Waveform tab.
    initial begin
        $dumpfile("tb_alu_param.vcd");
        $dumpvars(0, tb_alu_param);
    end

    // Thirteen stimulus slots, 20 ns each (total 260 ns).
    initial begin
        // --- SUM (op = 2'b00) ---
        op = 2'b00;
        a = 4'd0;  b = 4'd0;  #20;  // 0 + 0 = 0
        a = 4'd3;  b = 4'd5;  #20;  // 3 + 5 = 8
        a = 4'd9;  b = 4'd8;  #20;  // 9 + 8 = 17  (carry, overflow)
        a = 4'd15; b = 4'd15; #20;  // 15 + 15 = 30
        a = 4'd15; b = 4'd1;  #20;  // 15 + 1 = 16  (carry, y = 0)

        // --- SUB (op = 2'b01) ---
        op = 2'b01;
        a = 4'd10; b = 4'd3;  #20;  // 10 - 3 = 7
        a = 4'd1;  b = 4'd2;  #20;  // 1 - 2 = 15  (borrow)
        a = 4'd7;  b = 4'd7;  #20;  // 7 - 7 = 0
        a = 4'd7;  b = 4'd15; #20;  // 7 - 15 = 8  (borrow, overflow)

        // --- AND (op = 2'b10) ---
        op = 2'b10;
        a = 4'b1100; b = 4'b1010; #20;  // 1000
        a = 4'b1111; b = 4'b0101; #20;  // 0101

        // --- OR (op = 2'b11) ---
        op = 2'b11;
        a = 4'b1100; b = 4'b1010; #20;  // 1110
        a = 4'b0000; b = 4'b0000; #20;  // 0000

        $finish;
    end

endmodule