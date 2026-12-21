`timescale 1ns / 1ps

module tb_half_adder;

    reg  a;
    reg  b;
    wire sum;
    wire carry;

    // Device under test
    half_adder DUT (
        .a(a),
        .b(b),
        .sum(sum),
        .carry(carry)
    );

    // Initial values
    initial begin
        a = 1'b0;
        b = 1'b0;
    end

    // Icarus Verilog requires the testbench to request a VCD file.
    // OpenCircuitX uses this file to populate the Waveform tab.
    initial begin
        $dumpfile("tb_half_adder.vcd");
        $dumpvars(0, tb_half_adder);
    end

    // Walk through all four input combinations.
    // Each combination is held for 20 ns.
    initial begin
        a = 1'b0; b = 1'b0; #20;  // 00 -> sum = 0, carry = 0
        a = 1'b0; b = 1'b1; #20;  // 01 -> sum = 1, carry = 0
        a = 1'b1; b = 1'b0; #20;  // 10 -> sum = 1, carry = 0
        a = 1'b1; b = 1'b1; #20;  // 11 -> sum = 0, carry = 1
        $finish;
    end

endmodule
