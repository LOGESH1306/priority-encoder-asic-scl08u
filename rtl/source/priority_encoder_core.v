`timescale 1ns / 1ps

// 4-to-2 Combinational Priority Encoder Core
// Priority order (active-high inputs): in[3] > in[2] > in[1] > in[0]
// Active-high outputs: out[1:0], valid
module priority_encoder_core (
    input  wire [3:0] in,
    output reg  [1:0] out,
    output reg        valid
);

    always @(*) begin
        if (in[3]) begin
            out   = 2'b11;
            valid = 1'b1;
        end else if (in[2]) begin
            out   = 2'b10;
            valid = 1'b1;
        end else if (in[1]) begin
            out   = 2'b01;
            valid = 1'b1;
        end else if (in[0]) begin
            out   = 2'b00;
            valid = 1'b1;
        end else begin
            out   = 2'b00;
            valid = 1'b0;
        end
    end

endmodule
