`timescale 1ns / 1ps

module tb_full_adder;

    reg  a;
    reg  b;
    reg  cin;
    wire sum;
    wire cout;

    // Device under test
    full_adder DUT (
        .a(a),
        .b(b),
        .cin(cin),
        .sum(sum),
        .cout(cout)
    );

    // Initial values
    initial begin
        a   = 1'b0;
        b   = 1'b0;
        cin = 1'b0;
    end

    // Icarus Verilog requires the testbench to request a VCD file.
    // OpenCircuitX uses this file to populate the Waveform tab.
    initial begin
        $dumpfile("tb_full_adder.vcd");
        $dumpvars(0, tb_full_adder);
    end

    // Walk through all eight input combinations (2^3 = 8).
    // Each combination is held for 20 ns.
    initial begin
        a = 1'b0; b = 1'b0; cin = 1'b0; #20;  // 000 -> sum = 0, cout = 0
        a = 1'b0; b = 1'b0; cin = 1'b1; #20;  // 001 -> sum = 1, cout = 0
        a = 1'b0; b = 1'b1; cin = 1'b0; #20;  // 010 -> sum = 1, cout = 0
        a = 1'b0; b = 1'b1; cin = 1'b1; #20;  // 011 -> sum = 0, cout = 1
        a = 1'b1; b = 1'b0; cin = 1'b0; #20;  // 100 -> sum = 1, cout = 0
        a = 1'b1; b = 1'b0; cin = 1'b1; #20;  // 101 -> sum = 0, cout = 1
        a = 1'b1; b = 1'b1; cin = 1'b0; #20;  // 110 -> sum = 0, cout = 1
        a = 1'b1; b = 1'b1; cin = 1'b1; #20;  // 111 -> sum = 1, cout = 1
        $finish;
    end

endmodule
