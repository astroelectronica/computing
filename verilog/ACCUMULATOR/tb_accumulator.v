`timescale 1ns / 1ps

module tb_accumulator;

    reg        clk;
    reg        rst;
    reg        en;
    reg  [7:0] din;
    wire [7:0] acc;

    // Device under test (uses default WIDTH = 8)
    accumulator #(.WIDTH(8)) DUT (
        .clk (clk),
        .rst (rst),
        .en  (en),
        .din (din),
        .acc (acc)
    );

    // Clock generator: 10 ns period (100 MHz)
    always #5 clk = ~clk;

    // Initial values
    initial begin
        clk = 1'b0;
        rst = 1'b1;
        en  = 1'b0;
        din = 8'd0;
    end

    // Icarus Verilog requires the testbench to request a VCD file.
    // OpenCircuitX uses this file to populate the Waveform tab.
    initial begin
        $dumpfile("tb_accumulator.vcd");
        $dumpvars(0, tb_accumulator);
    end

    // Fourteen stimulus slots, 10 ns each (one clock edge per slot).
    // Each slot is one clock period, so the rising edge inside the
    // slot sees exactly the values applied at the start of the slot.
    initial begin
        // Slot 0 (0-10 ns): reset active
        rst = 1'b1; en = 1'b0; din = 8'd0;   #10;

        // Slot 1 (10-20 ns): release reset, add 5
        rst = 1'b0; en = 1'b1; din = 8'd5;   #10;

        // Slot 2 (20-30 ns): add 10   -> acc = 15
        rst = 1'b0; en = 1'b1; din = 8'd10;  #10;

        // Slot 3 (30-40 ns): add 20   -> acc = 35
        rst = 1'b0; en = 1'b1; din = 8'd20;  #10;

        // Slot 4 (40-50 ns): en = 0, din = 100 -> acc holds 35
        rst = 1'b0; en = 1'b0; din = 8'd100; #10;

        // Slot 5 (50-60 ns): add 5    -> acc = 40
        rst = 1'b0; en = 1'b1; din = 8'd5;   #10;

        // Slot 6 (60-70 ns): add 15   -> acc = 55
        rst = 1'b0; en = 1'b1; din = 8'd15;  #10;

        // Slot 7 (70-80 ns): add 25   -> acc = 80
        rst = 1'b0; en = 1'b1; din = 8'd25;  #10;

        // Slot 8 (80-90 ns): add 40   -> acc = 120
        rst = 1'b0; en = 1'b1; din = 8'd40;  #10;

        // Slot 9 (90-100 ns): add 60  -> acc = 180
        rst = 1'b0; en = 1'b1; din = 8'd60;  #10;

        // Slot 10 (100-110 ns): add 75 -> acc = 255 (8-bit max)
        rst = 1'b0; en = 1'b1; din = 8'd75;  #10;

        // Slot 11 (110-120 ns): add 1 -> 256 wraps to 0 (8-bit)
        rst = 1'b0; en = 1'b1; din = 8'd1;   #10;

        // Slot 12 (120-130 ns): reset pulse (asynchronous clear)
        rst = 1'b1; en = 1'b0; din = 8'd0;   #10;

        // Slot 13 (130-140 ns): release reset, add 1 -> acc = 1
        rst = 1'b0; en = 1'b1; din = 8'd1;   #10;

        $finish;
    end

endmodule