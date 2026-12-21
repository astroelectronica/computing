`timescale 1ns / 1ps

module tb_adder_4bits;

    reg  [3:0] a;
    reg  [3:0] b;
    reg        cin;
    wire [3:0] sum;
    wire       cout;

    // Device under test
    adder_4bits DUT (
        .a(a),
        .b(b),
        .cin(cin),
        .sum(sum),
        .cout(cout)
    );

    // Initial values
    initial begin
        a   = 4'd0;
        b   = 4'd0;
        cin = 1'b0;
    end

    // Icarus Verilog requires the testbench to request a VCD file.
    // OpenCircuitX uses this file to populate the Waveform tab.
    initial begin
        $dumpfile("tb_adder_4bits.vcd");
        $dumpvars(0, tb_adder_4bits);
    end

    // Ten representative test cases, 20 ns each (total 200 ns).
    // Exhaustive testing would need 2^9 = 512 combinations; these
    // cases cover the interesting corners of the design space.
    initial begin
        // Case 1: 0 + 0 + 0 = 0
        a = 4'd0;  b = 4'd0;  cin = 1'b0; #20;

        // Case 2: 1 + 2 + 0 = 3  (basic addition, no carry)
        a = 4'd1;  b = 4'd2;  cin = 1'b0; #20;

        // Case 3: 7 + 8 + 0 = 15 (maximum sum without overflow)
        a = 4'd7;  b = 4'd8;  cin = 1'b0; #20;

        // Case 4: 10 + 5 + 0 = 15 (different operands, same sum)
        a = 4'd10; b = 4'd5;  cin = 1'b0; #20;

        // Case 5: 12 + 3 + 0 = 15 (different operands, same sum)
        a = 4'd12; b = 4'd3;  cin = 1'b0; #20;

        // Case 6: 15 + 1 + 0 = 16 (smallest overflow)
        a = 4'd15; b = 4'd1;  cin = 1'b0; #20;

        // Case 7: 15 + 15 + 0 = 30 (maximum without carry-in)
        a = 4'd15; b = 4'd15; cin = 1'b0; #20;

        // Case 8: 0 + 0 + 1 = 1  (cin only, no addition)
        a = 4'd0;  b = 4'd0;  cin = 1'b1; #20;

        // Case 9: 7 + 8 + 1 = 16 (overflow with cin)
        a = 4'd7;  b = 4'd8;  cin = 1'b1; #20;

        // Case 10: 15 + 15 + 1 = 31 (absolute maximum)
        a = 4'd15; b = 4'd15; cin = 1'b1; #20;

        $finish;
    end

endmodule
