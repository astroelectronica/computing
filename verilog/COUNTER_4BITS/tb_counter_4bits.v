`timescale 1ns / 1ps

module tb_counter_4bits;

    reg        clk;
    reg        rst;
    reg        en;
    wire [3:0] q;

    // Device under test
    counter_4bits DUT (
        .clk(clk),
        .rst(rst),
        .en(en),
        .q(q)
    );

    // Clock generator: 10 ns period (100 MHz)
    always #5 clk = ~clk;

    // Initial values
    initial begin
        clk = 1'b0;
        rst = 1'b1;
        en  = 1'b0;
    end

    // Icarus Verilog requires the testbench to request a VCD file.
    // OpenCircuitX uses this file to populate the Waveform tab.
    initial begin
        $dumpfile("tb_counter_4bits.vcd");
        $dumpvars(0, tb_counter_4bits);
    end

    // Stimulus sequence
    initial begin
        // Hold reset for 12 ns (two clock edges)
        #12 rst = 1'b0;

        // Enable the counter and let it run for 20 clock cycles
        // (20 * 10 ns = 200 ns). It will count from 0 to 19 and wrap
        // around at 15.
        #2  en = 1'b1;

        // Let the counter run
        #200 en = 1'b0;   // Disable: q should hold its value

        // Wait a few more cycles to observe the hold behavior
        #40;

        // Pulse reset again (asynchronous)
        #2  rst = 1'b1;
        #10 rst = 1'b0;

        // Re-enable and run for a few more cycles
        #2  en = 1'b1;
        #50 en = 1'b0;

        #20 $finish;
    end

endmodule