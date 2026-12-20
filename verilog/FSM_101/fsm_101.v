`timescale 1ns / 1ps

// Moore FSM: detector of the sequence "101" on a serial input.
// The output dout is 1 only when the FSM is in state S3 (detected).
//
// Overlap handling:
//   - After detecting "101" (state S3), if din=1 -> S1 (that '1' can start
//     a new "101": "1011" has a '1' that could become the start).
//   - After detecting "101" (state S3), if din=0 -> S2 (the last two
//     bits are "10": "1010" has "10" that could become the start).
//
// State encoding (2 bits for 4 states):
//   S0 = IDLE      (no "1" seen)
//   S1 = GOT_1     ("1" seen)
//   S2 = GOT_10    ("10" seen)
//   S3 = DETECTED  ("101" seen; dout = 1)
module fsm_101 (
    input  wire clk,
    input  wire rst,
    input  wire din,
    output reg  dout
);

    localparam S0 = 2'b00;
    localparam S1 = 2'b01;
    localparam S2 = 2'b10;
    localparam S3 = 2'b11;

    reg [1:0] state;
    reg [1:0] next_state;

    // --- Sequential block: state register ---
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= S0;
        end else begin
            state <= next_state;
        end
    end

    // --- Combinational block: next-state and output logic ---
    always @(*) begin
        // Defaults: hold state, output low
        next_state = state;
        dout       = 1'b0;

        case (state)
            S0: next_state = din ? S1 : S0;
            S1: next_state = din ? S1 : S2;
            S2: next_state = din ? S3 : S0;
            S3: begin
                dout       = 1'b1;             // Moore output
                next_state = din ? S1 : S2;
            end
            default: next_state = S0;
        endcase
    end

endmodule