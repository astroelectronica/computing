`timescale 1ns / 1ps

module tb_not_gate;

    reg  a;
    wire y;

    // Device under test
    not_gate DUT (
        .a(a),
        .y(y)
    );

    // Initial values
    initial begin
        a = 1'b0;
    end

    // Icarus Verilog requires the testbench to request a VCD file.
    // OpenCircuitX uses this file to populate the Waveform tab.
    initial begin
        $dumpfile("tb_not_gate.vcd");
        $dumpvars(0, tb_not_gate);
    end

    // Walk through both input combinations.
    // Each combination is held for 20 ns.
    initial begin
        a = 1'b0; #20;  // 0 -> y = 1
        a = 1'b1; #20;  // 1 -> y = 0
        $finish;
    end

endmodule

