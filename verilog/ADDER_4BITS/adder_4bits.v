`timescale 1ns / 1ps

// ---------------------------------------------------------------------------
// Full-adder sub-module (reused for each bit of the 4-bit adder)
// ---------------------------------------------------------------------------
module full_adder (
    input  wire a,
    input  wire b,
    input  wire cin,
    output wire sum,
    output wire cout
);

    assign sum  = a ^ b ^ cin;
    assign cout = (a & b) | (cin & (a ^ b));

endmodule

// ---------------------------------------------------------------------------
// 4-bit ripple-carry adder
//
// Built from four full-adders chained through internal carry wires c[1..3].
//   c[0] = cin
//   c[1] = carry out of bit 0   -> carry in of bit 1
//   c[2] = carry out of bit 1   -> carry in of bit 2
//   c[3] = carry out of bit 2   -> carry in of bit 3
//   c[4] = carry out of bit 3   -> cout
// ---------------------------------------------------------------------------
module adder_4bits (
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       cin,
    output wire [3:0] sum,
    output wire       cout
);

    // Internal carry chain: 5 wires, from cin up to cout
    wire [4:0] c;

    assign c[0] = cin;

    // Instantiate 4 full-adders using a generate loop
    genvar i;
    generate
        for (i = 0; i < 4; i = i + 1) begin : g_fa
            full_adder fa (
                .a    (a[i]),
                .b    (b[i]),
                .cin  (c[i]),
                .sum  (sum[i]),
                .cout (c[i+1])
            );
        end
    endgenerate

    assign cout = c[4];

endmodule