`timescale 1ns / 1ps

module tb_seq_mult;

    reg         clk;
    reg         rst;
    reg         start;
    reg  [3:0]  a_in;
    reg  [3:0]  b_in;
    wire [7:0]  p_out;
    wire        busy;
    wire        done;

    // Device under test (WIDTH = 4)
    seq_mult #(.WIDTH(4)) DUT (
        .clk   (clk),
        .rst   (rst),
        .start (start),
        .a_in  (a_in),
        .b_in  (b_in),
        .p_out (p_out),
        .busy  (busy),
        .done  (done)
    );

    // Clock generator: 10 ns period (100 MHz)
    always #5 clk = ~clk;

    // Initial values
    initial begin
        clk   = 1'b0;
        rst   = 1'b1;
        start = 1'b0;
        a_in  = 4'd0;
        b_in  = 4'd0;
    end

    // Icarus Verilog requires the testbench to request a VCD file.
    initial begin
        $dumpfile("tb_seq_mult.vcd");
        $dumpvars(0, tb_seq_mult);
    end

    // Stimulus: five multiplications, each triggered by a start pulse.
    // The testbench waits for "done" to go high, prints the result,
    // drops "start", waits for "done" to go low (back to IDLE), and
    // proceeds to the next test.
    initial begin
        // Hold reset for 12 ns
        #12 rst = 1'b0;

        // --- Test 1: 3 * 5 = 15 ---
        a_in  = 4'd3;  b_in = 4'd5;  start = 1'b1;
        @(posedge done);
        #1;
        $display("Test 1: %0d * %0d = %0d (expected 15)", a_in, b_in, p_out);
        start = 1'b0;
        @(negedge done);
        @(negedge clk);

        // --- Test 2: 7 * 7 = 49 ---
        a_in  = 4'd7;  b_in = 4'd7;  start = 1'b1;
        @(posedge done);
        #1;
        $display("Test 2: %0d * %0d = %0d (expected 49)", a_in, b_in, p_out);
        start = 1'b0;
        @(negedge done);
        @(negedge clk);

        // --- Test 3: 15 * 15 = 225 (maximum for 4-bit operands) ---
        a_in  = 4'd15; b_in = 4'd15; start = 1'b1;
        @(posedge done);
        #1;
        $display("Test 3: %0d * %0d = %0d (expected 225)", a_in, b_in, p_out);
        start = 1'b0;
        @(negedge done);
        @(negedge clk);

        // --- Test 4: 0 * 15 = 0 ---
        a_in  = 4'd0;  b_in = 4'd15; start = 1'b1;
        @(posedge done);
        #1;
        $display("Test 4: %0d * %0d = %0d (expected 0)", a_in, b_in, p_out);
        start = 1'b0;
        @(negedge done);
        @(negedge clk);

        // --- Test 5: 1 * 1 = 1 ---
        a_in  = 4'd1;  b_in = 4'd1;  start = 1'b1;
        @(posedge done);
        #1;
        $display("Test 5: %0d * %0d = %0d (expected 1)", a_in, b_in, p_out);
        start = 1'b0;
        @(negedge done);
        @(negedge clk);

        #10;
        $finish;
    end

endmodule