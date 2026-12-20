`timescale 1ns / 1ps

// Parameterizable N-bit ALU.
// Four operations selected by op[1:0]:
//   2'b00 : SUM  ->  y = a + b         (carry = unsigned carry)
//   2'b01 : SUB  ->  y = a - b         (carry = borrow)
//   2'b10 : AND  ->  y = a & b         (carry = 0)
//   2'b11 : OR   ->  y = a | b         (carry = 0)
//
// Flags:
//   zero      : 1 if y == 0
//   carry     : unsigned carry (SUM) or borrow (SUB); 0 for AND/OR
//   overflow  : signed overflow (SUM/SUB only); 0 for AND/OR
//   sign      : y[WIDTH-1] (MSB of the result)
module alu_param #(
    parameter WIDTH = 4
)(
    input  wire [WIDTH-1:0] a,
    input  wire [WIDTH-1:0] b,
    input  wire [1:0]       op,
    output reg  [WIDTH-1:0] y,
    output reg              zero,
    output reg              carry,
    output reg              overflow,
    output wire             sign
);

    // Operation codes (fixed constants, not overridable)
    localparam OP_SUM = 2'b00;
    localparam OP_SUB = 2'b01;
    localparam OP_AND = 2'b10;
    localparam OP_OR  = 2'b11;

    // Temporary register used for signed overflow detection
    reg [WIDTH:0] temp;

    // Combinational block: recomputed whenever a, b or op change
    always @(*) begin
        // Safe defaults to avoid latch inference
        y        = {WIDTH{1'b0}};
        carry    = 1'b0;
        overflow = 1'b0;
        temp     = {(WIDTH+1){1'b0}};

        case (op)
            OP_SUM: begin
                // Unsigned addition with carry: target is WIDTH+1 bits
                {carry, y} = {1'b0, a} + {1'b0, b};

                // Sign-extended addition for signed overflow detection
                temp     = {a[WIDTH-1], a} + {b[WIDTH-1], b};
                overflow = temp[WIDTH] ^ temp[WIDTH-1];
            end
            OP_SUB: begin
                // Unsigned subtraction with borrow: target is WIDTH+1 bits
                {carry, y} = {1'b0, a} - {1'b0, b};

                // Sign-extended subtraction for signed overflow detection
                temp     = {a[WIDTH-1], a} - {b[WIDTH-1], b};
                overflow = temp[WIDTH] ^ temp[WIDTH-1];
            end
            OP_AND: begin
                y = a & b;
                // carry and overflow remain at their default 0
            end
            OP_OR: begin
                y = a | b;
                // carry and overflow remain at their default 0
            end
        endcase

        // Zero flag is computed after y has its final value
        zero = (y == {WIDTH{1'b0}});
    end

    // Sign flag: MSB of the result
    assign sign = y[WIDTH-1];

endmodule