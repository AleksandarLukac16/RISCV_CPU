`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 12/12/2026 09:39:50 PM
// Design Name:
// Module Name: SignExtend
// Project Name:
// Target Devices:
// Tool Versions:
// Description:
//
// Dependencies:
//
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
//
//////////////////////////////////////////////////////////////////////////////////

`include "constants.vh"

module SignExtend(
    input [31:7] immed,
    input [2:0]immed_op,
    output reg [`WIDTH-1:0] result
    );



    always@(*)begin
        case (immed_op)
            `TYPE_I: result = {{20{immed[31]}}, immed[31:20]};
            `TYPE_S: result = {{20{immed[31]}}, immed[31:25], immed[11:7]};
            `TYPE_B: result = {{19{immed[31]}}, immed[31], immed[7], immed[30:25], immed[11:8], 1'b0};
            `TYPE_U: result = {immed[31:12], 12'b0};
            `TYPE_J: result = {{11{immed[31]}}, immed[31], immed[19:12], immed[20], immed[30:21], 1'b0};
            default: result = {`WIDTH{1'b0}};
        endcase
    end




endmodule
