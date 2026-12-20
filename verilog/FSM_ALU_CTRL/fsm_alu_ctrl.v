`timescale 1ns / 1ps

// ---------------------------------------------------------------------------
// ALU sub-module (reused from alu_param.v)
// ---------------------------------------------------------------------------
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

    localparam OP_SUM = 2'b00;
    localparam OP_SUB = 2'b01;
    localparam OP_AND = 2'b10;
    localparam OP_OR  = 2'b11;

    reg [WIDTH:0] temp;

    always @(*) begin
        y        = {WIDTH{1'b0}};
        carry    = 1'b0;
        overflow = 1'b0;
        temp     = {(WIDTH+1){1'b0}};

        case (op)
            OP_SUM: begin
                {carry, y} = {1'b0, a} + {1'b0, b};
                temp       = {a[WIDTH-1], a} + {b[WIDTH-1], b};
                overflow   = temp[WIDTH] ^ temp[WIDTH-1];
            end
            OP_SUB: begin
                {carry, y} = {1'b0, a} - {1'b0, b};
                temp       = {a[WIDTH-1], a} - {b[WIDTH-1], b};
                overflow   = temp[WIDTH] ^ temp[WIDTH-1];
            end
            OP_AND: y = a & b;
            OP_OR:  y = a | b;
        endcase

        zero = (y == {WIDTH{1'b0}});
    end

    assign sign = y[WIDTH-1];

endmodule

// ---------------------------------------------------------------------------
// FSM-controlled conditional accumulator.
//
// The FSM reads the ALU flags to decide its next state:
//   S_CHECK : ALU computes acc - din (SUB). carry = borrow = (acc < din).
//             If carry = 1 (acc < din), go to S_ADD; else stay in S_CHECK.
//   S_ADD   : ALU computes acc + din (SUM). acc <= ALU.y. Go back to S_CHECK.
//
// The output "busy" is high while the FSM is in S_ADD (performing the add).
// ---------------------------------------------------------------------------
module fsm_alu_ctrl #(
    parameter WIDTH = 4
)(
    input  wire             clk,
    input  wire             rst,
    input  wire [WIDTH-1:0] din,
    output reg  [WIDTH-1:0] acc,
    output wire             busy
);

    localparam S_CHECK = 1'b0;
    localparam S_ADD   = 1'b1;

    reg state;
    reg next_state;

    // ALU control and observation signals
    reg  [1:0]       alu_op;
    wire [WIDTH-1:0] alu_y;
    wire             alu_zero;
    wire             alu_carry;
    wire             alu_overflow;
    wire             alu_sign;

    // ALU instance
    alu_param #(.WIDTH(WIDTH)) ALU (
        .a        (acc),
        .b        (din),
        .op       (alu_op),
        .y        (alu_y),
        .zero     (alu_zero),
        .carry    (alu_carry),
        .overflow (alu_overflow),
        .sign     (alu_sign)
    );

    // --- State register ---
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= S_CHECK;
        end else begin
            state <= next_state;
        end
    end

    // --- Next-state and ALU operation selection ---
    always @(*) begin
        // Defaults
        alu_op     = 2'b01;   // SUB: acc - din
        next_state = state;

        case (state)
            S_CHECK: begin
                alu_op = 2'b01;                 // SUB
                if (alu_carry)                  // borrow = (acc < din)
                    next_state = S_ADD;
                else
                    next_state = S_CHECK;
            end
            S_ADD: begin
                alu_op     = 2'b00;             // SUM: acc + din
                next_state = S_CHECK;
            end
            default: next_state = S_CHECK;
        endcase
    end

    // --- Accumulator register ---
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            acc <= {WIDTH{1'b0}};
        end else if (state == S_ADD) begin
            acc <= alu_y;
        end
    end

    // --- Busy output ---
    assign busy = (state == S_ADD);

endmodule