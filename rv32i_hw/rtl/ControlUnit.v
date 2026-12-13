`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/13/2026 01:18:40 PM
// Design Name: 
// Module Name: ControlUnit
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

module ControlUnit(

    input [6:0]     opcode,
    input [14:12]   func3,
    input [31:25]   func7,
    input           zero,
    output          pcSel,
    output [1:0]    resultSel,
    output          memWrite,
    output [3:0]    ALUCtrl,
    output          ALUsrc1,
    output          ALUsrc2,
    output [2:0]    immCrtl
    );

    localparam ALU_OPS = 7'b0110011;
    localparam ALU_IOPS = 7'b0010011;
    localparam LUI = 7'b0110111;
    localparam AUIPC = 7'b0010111;
    localparam LOAD = 7'b0000011;
    localparam STORE = 7'b0100011;
    localparam BRANCH = 7'b1100011;
    

    localparam [3:0] ADD  = `ADD;
    localparam [3:0] SUB  = `SUB;
    localparam [3:0] SLL  = `SLL;
    localparam [3:0] SLT  = `SLT;
    localparam [3:0] SLTU = `SLTU;
    localparam [3:0] XOR  = `XOR;
    localparam [3:0] SRL  = `SRL;
    localparam [3:0] SRA  = `SRA;
    localparam [3:0] OR   = `OR;
    localparam [3:0] AND  = `AND;


    localparam [2:0] ARITHMETIC = 3'b000;


    always @(*) begin
        
        case (opcode)
            ALU_OPS:begin 
                case (func3)
                    ARITHMETIC:
                        if(func7 == 7'b0000000 )begin 
                            ALUCtrl = ADD;
                            // here i drive mux-es 
                        end 
                        else if(func7 == 7'b0100000)begin 
                            ALUCtrl = SUB;
                            // here i drive mux-es
                        end
                endcase
            end
            ALU_IOPS:
            LUI:
            AUIPC:
            LOAD:
            STORE:
            BRANCH: 
            default: 
        endcase

    end





endmodule
