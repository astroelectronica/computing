`timescale 1ns / 1ps

module tb_adder_param;

    // 4-bit instance signals
    reg  [3:0] a4, b4;
    reg        cin4;
    wire [3:0] sum4;
    wire       cout4;

    // 8-bit instance signals
    reg  [7:0] a8, b8;
    reg        cin8;
    wire [7:0] sum8;
    wire       cout8;

    // 4-bit instance (WIDTH overridden to 4)
    adder_param #(.WIDTH(4)) UUT4 (
        .a    (a4),
        .b    (b4),
        .cin  (cin4),
        .sum  (sum4),
        .cout (cout4)
    );

    // 8-bit instance (uses the default WIDTH = 8)
    adder_param #(.WIDTH(8)) UUT8 (
        .a    (a8),
        .b    (b8),
        .cin  (cin8),
        .sum  (sum8),
        .cout (cout8)
    );

    // Initial values
    initial begin
        a4   = 4'd0;   b4   = 4'd0;   cin4 = 1'b0;
        a8   = 8'd0;   b8   = 8'd0;   cin8 = 1'b0;
    end

    // Icarus Verilog requires the testbench to request a VCD file.
    // OpenCircuitX uses this file to populate the Waveform tab.
    initial begin
        $dumpfile("tb_adder_param.vcd");
        $dumpvars(0, tb_adder_param);
    end

    // Seven representative test slots, 20 ns each (total 140 ns).
    // The two adders are driven in parallel with independent stimuli so
    // both widths can be observed in the same simulation.
    initial begin
        // Slot 0: 4b 0+0+0=0;    8b 0+0+0=0
        a4 = 4'd0;   b4 = 4'd0;   cin4 = 1'b0;
        a8 = 8'd0;   b8 = 8'd0;   cin8 = 1'b0;   #20;

        // Slot 1: 4b 1+2+0=3;    8b 100+50+0=150
        a4 = 4'd1;   b4 = 4'd2;   cin4 = 1'b0;
        a8 = 8'd100; b8 = 8'd50;  cin8 = 1'b0;   #20;

        // Slot 2: 4b 7+8+0=15;   8b 200+55+0=255
        a4 = 4'd7;   b4 = 4'd8;   cin4 = 1'b0;
        a8 = 8'd200; b8 = 8'd55;  cin8 = 1'b0;   #20;

        // Slot 3: 4b 15+1+0=16;  8b 255+1+0=256
        a4 = 4'd15;  b4 = 4'd1;   cin4 = 1'b0;
        a8 = 8'd255; b8 = 8'd1;   cin8 = 1'b0;   #20;

        // Slot 4: 4b 15+15+0=30; 8b 255+255+0=510
        a4 = 4'd15;  b4 = 4'd15;  cin4 = 1'b0;
        a8 = 8'd255; b8 = 8'd255; cin8 = 1'b0;   #20;

        // Slot 5: 4b 15+15+1=31; 8b 255+255+1=511
        a4 = 4'd15;  b4 = 4'd15;  cin4 = 1'b1;
        a8 = 8'd255; b8 = 8'd255; cin8 = 1'b1;   #20;

        // Slot 6: 4b 0+0+1=1;    8b 0+0+1=1
        a4 = 4'd0;   b4 = 4'd0;   cin4 = 1'b1;
        a8 = 8'd0;   b8 = 8'd0;   cin8 = 1'b1;   #20;

        $finish;
    end

endmodule