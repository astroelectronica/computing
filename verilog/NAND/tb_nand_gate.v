`timescale 1ns / 1ps

module tb_nand_gate;

    reg  a;
    reg  b;
    wire y;

    // Device under test
    nand_gate DUT (
        .a(a),
        .b(b),
        .y(y)
    );

    // Initial values
    initial begin
        a = 1'b0;
        b = 1'b0;
    end

    // Icarus Verilog requires the testbench to request a VCD file.
    // OpenCircuitX uses this file to populate the Waveform tab.
    initial begin
        $dumpfile("tb_nand_gate.vcd");
        $dumpvars(0, tb_nand_gate);
    end

    // Walk through all four input combinations.
    // Each combination is held for 20 ns.
    initial begin
        a = 1'b0; b = 1'b0; #20;  // 00 -> y = 1
        a = 1'b0; b = 1'b1; #20;  // 01 -> y = 1
        a = 1'b1; b = 1'b0; #20;  // 10 -> y = 1
        a = 1'b1; b = 1'b1; #20;  // 11 -> y = 0
        $finish;
    end

endmodule

