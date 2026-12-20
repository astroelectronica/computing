`timescale 1ns / 1ps

module tb_fsm_alu_ctrl;

    reg        clk;
    reg        rst;
    reg  [3:0] din;
    wire [3:0] acc;
    wire       busy;

    // Device under test
    fsm_alu_ctrl #(.WIDTH(4)) DUT (
        .clk  (clk),
        .rst  (rst),
        .din  (din),
        .acc  (acc),
        .busy (busy)
    );

    // Clock generator: 10 ns period (100 MHz)
    always #5 clk = ~clk;

    // Initial values
    initial begin
        clk = 1'b0;
        rst = 1'b1;
        din = 4'd0;
    end

    // Icarus Verilog requires the testbench to request a VCD file.
    // OpenCircuitX uses this file to populate the Waveform tab.
    initial begin
        $dumpfile("tb_fsm_alu_ctrl.vcd");
        $dumpvars(0, tb_fsm_alu_ctrl);
    end

    // Stimulus: six din values, 20 ns each (total 132 ns).
    initial begin
        // Hold reset for 12 ns
        #12 rst = 1'b0;

        // Slot 1: din = 5, acc = 0 -> 0 < 5 -> add -> acc = 5
        din = 4'd5;  #20;

        // Slot 2: din = 3, acc = 5 -> 5 < 3? no -> stay -> acc = 5
        din = 4'd3;  #20;

        // Slot 3: din = 10, acc = 5 -> 5 < 10 -> add -> acc = 15
        din = 4'd10; #20;

        // Slot 4: din = 8, acc = 15 -> 15 < 8? no -> stay -> acc = 15
        din = 4'd8;  #20;

        // Slot 5: din = 12, acc = 15 -> 15 < 12? no -> stay -> acc = 15
        din = 4'd12; #20;

        // Slot 6: din = 14, acc = 15 -> 15 < 14? no -> stay -> acc = 15
        din = 4'd14; #20;

        $finish;
    end

endmodule