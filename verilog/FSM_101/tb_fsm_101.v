`timescale 1ns / 1ps

module tb_fsm_101;

    reg  clk;
    reg  rst;
    reg  din;
    wire dout;

    // Device under test
    fsm_101 DUT (
        .clk  (clk),
        .rst  (rst),
        .din  (din),
        .dout (dout)
    );

    // Clock generator: 10 ns period (100 MHz)
    always #5 clk = ~clk;

    // Initial values
    initial begin
        clk = 1'b0;
        rst = 1'b1;
        din = 1'b0;
    end

    // Icarus Verilog requires the testbench to request a VCD file.
    // OpenCircuitX uses this file to populate the Waveform tab.
    initial begin
        $dumpfile("tb_fsm_101.vcd");
        $dumpvars(0, tb_fsm_101);
    end

    // Stimulus. din is changed in the middle of the low phase of the
    // clock (at the falling edge), so each bit is stable at the next
    // rising edge, when the FSM samples it.
    //
    // Posedges: 5, 15, 25, 35, 45, ...
    // din changes: 20, 30, 40, 50, 60, ...
    initial begin
        // Hold reset for 12 ns (two clock edges)
        #12 rst = 1'b0;

        // --- Sequence 1: "101" (should be detected) ---
        #8  din = 1'b1;   // t=20 -> sampled at posedge 25  (S0->S1)
        #10 din = 1'b0;   // t=30 -> sampled at posedge 35  (S1->S2)
        #10 din = 1'b1;   // t=40 -> sampled at posedge 45  (S2->S3, dout=1)

        // --- Break (two zeros to return to IDLE) ---
        #10 din = 1'b0;   // t=50 -> sampled at posedge 55  (S3->S2)
        #10 din = 1'b0;   // t=60 -> sampled at posedge 65  (S2->S0)

        // --- Sequence 2: "1100" (should NOT be detected) ---
        #10 din = 1'b1;   // t=70 -> sampled at posedge 75  (S0->S1)
        #10 din = 1'b1;   // t=80 -> sampled at posedge 85  (S1->S1)
        #10 din = 1'b0;   // t=90 -> sampled at posedge 95  (S1->S2)
        #10 din = 1'b0;   // t=100 -> sampled at posedge 105 (S2->S0)

        // --- Sequence 3: "10101" (overlap: two detections) ---
        #10 din = 1'b1;   // t=110 -> sampled at posedge 115 (S0->S1)
        #10 din = 1'b0;   // t=120 -> sampled at posedge 125 (S1->S2)
        #10 din = 1'b1;   // t=130 -> sampled at posedge 135 (S2->S3, 1st detection)
        #10 din = 1'b0;   // t=140 -> sampled at posedge 145 (S3->S2)
        #10 din = 1'b1;   // t=150 -> sampled at posedge 155 (S2->S3, 2nd detection)

        #20 $finish;
    end

endmodule