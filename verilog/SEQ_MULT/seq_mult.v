`timescale 1ns / 1ps

// ---------------------------------------------------------------------------
// Sequential multiplier: shift-and-add algorithm.
//
// Product P (2*WIDTH bits) = a_in * b_in (both WIDTH bits, unsigned).
//
// Algorithm (WIDTH iterations):
//   P = 0; A = {0..0, a_in}; B = b_in; count = WIDTH
//   for i in 0..WIDTH-1:
//       if B[0] == 1: P = P + A
//       A = A << 1
//       B = B >> 1
//       count = count - 1
//
// Architecture:
//   - Control unit (FSM)  : S_IDLE -> S_RUN (WIDTH times) -> S_DONE
//   - Datapath            : A, B, P registers + adder (P + A)
//   The FSM's next-state depends on a datapath signal (count == 1).
// ---------------------------------------------------------------------------
module seq_mult #(
    parameter WIDTH = 4
)(
    input  wire                 clk,
    input  wire                 rst,
    input  wire                 start,
    input  wire [WIDTH-1:0]     a_in,
    input  wire [WIDTH-1:0]     b_in,
    output reg  [2*WIDTH-1:0]   p_out,
    output wire                 busy,
    output wire                 done
);

    // State encoding
    localparam S_IDLE = 2'b00;
    localparam S_RUN  = 2'b01;
    localparam S_DONE = 2'b10;

    // Counter width: enough to hold 0..WIDTH
    localparam COUNT_WIDTH = $clog2(WIDTH + 1);

    // Control unit state
    reg [1:0] state;
    reg [1:0] next_state;

    // Datapath registers
    reg [2*WIDTH-1:0]       A;     // multiplicand, shifted left
    reg [WIDTH-1:0]         B;     // multiplier, shifted right
    reg [COUNT_WIDTH-1:0]   count; // iteration counter

    // --- State register (sequential) ---
    always @(posedge clk or posedge rst) begin
        if (rst)
            state <= S_IDLE;
        else
            state <= next_state;
    end

    // --- Next-state logic (combinational) ---
    // The transition S_RUN -> S_DONE depends on the datapath counter.
    always @(*) begin
        next_state = state;
        case (state)
            S_IDLE: if (start)        next_state = S_RUN;
            S_RUN:  if (count == 1)   next_state = S_DONE;
            S_DONE: if (!start)       next_state = S_IDLE;
            default:                  next_state = S_IDLE;
        endcase
    end

    // --- Datapath (sequential) ---
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            A     <= {(2*WIDTH){1'b0}};
            B     <= {WIDTH{1'b0}};
            p_out <= {(2*WIDTH){1'b0}};
            count <= {COUNT_WIDTH{1'b0}};
        end else if (state == S_IDLE && start) begin
            // Load operands
            A     <= {{WIDTH{1'b0}}, a_in};
            B     <= b_in;
            p_out <= {(2*WIDTH){1'b0}};
            count <= WIDTH[COUNT_WIDTH-1:0];
        end else if (state == S_RUN) begin
            // One iteration of shift-and-add
            if (B[0])
                p_out <= p_out + A;
            A     <= A << 1;
            B     <= B >> 1;
            count <= count - 1;
        end
    end

    // Status outputs
    assign busy = (state == S_RUN);
    assign done = (state == S_DONE);

endmodule