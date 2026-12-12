`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 12/12/2026 07:53:01 PM
// Design Name:
// Module Name: ALU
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

module ALU(
    input [`WIDTH-1:0] srcA,
    input [`WIDTH-1:0] srcB,
    input [3:0] alu_op,
    output reg [`WIDTH-1:0] result,
    output zero
    );

    localparam [3:0] ADD  = 4'b0000;
    localparam [3:0] SUB  = 4'b0001;
    localparam [3:0] SLL  = 4'b0010;
    localparam [3:0] SLT  = 4'b0011;
    localparam [3:0] SLTU = 4'b0100;
    localparam [3:0] XOR  = 4'b0101;
    localparam [3:0] SRL  = 4'b0110;
    localparam [3:0] SRA  = 4'b0111;
    localparam [3:0] OR   = 4'b1000;
    localparam [3:0] AND  = 4'b1001;


    always@(*)begin
        case (alu_op)
            ADD:    result = srcA + srcB;
            SUB:    result = srcA - srcB;
            SLL:    result = srcA << srcB[4:0];
            SLT:    result = ($signed (srcA) < $signed(srcB)) ? 1 : 0 ;
            SLTU:   result = srcA < srcB ? 1 : 0 ;
            XOR:    result = srcA ^ srcB;
            SRL:    result = srcA >> srcB[4:0];
            SRA:    result = $signed(srcA) >>> srcB[4:0];
            OR:     result = srcA | srcB;
            AND:    result = srcA & srcB;
            default: result = {`WIDTH{1'b0}};
        endcase
    end

    assign zero = (result == {`WIDTH{1'b0}});


endmodule
