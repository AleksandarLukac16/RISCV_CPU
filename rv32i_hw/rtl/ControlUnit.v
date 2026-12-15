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


    localparam [2:0] ARITHMETIC  = 3'b000;
    localparam [2:0] SHIFT_LEFT  = 3'b001;
    localparam [2:0] SET_LESS    = 3'b010;
    localparam [2:0] SET_LESS_U  = 3'b011;
    localparam [2:0] LOGIC_XOR   = 3'b100;
    localparam [2:0] SHIFT_RIGHT = 3'b101;
    localparam [2:0] LOGIC_OR    = 3'b110;
    localparam [2:0] LOGIC_AND   = 3'b111;


    always @(*) begin
        
        case (opcode)
            ALU_OPS , ALU_IOPS:begin 
                if(opcode == ALU_OPS)begin 

                    //here i drive muxes for ALU_OPS

                end
                else begin 
                    //here i drive muxes for ALU_IOPS
                end
                case (func3)
                    ARITHMETIC:
                        if(opcode == ALU_IOPS)begin 
                            ALUCtrl = ADD;
                        end 
                        else begin 
                            if(func7 == 7'b0000000)begin 
                                ALUCtrl = ADD;
                            end 
                            else if(func7 == 7'b0100000)begin 
                                ALUCtrl = SUB;
                            end
                        end

                    SHIFT_LEFT: begin
                        ALUCtrl = SLL;
                        
                    end
                    SET_LESS: begin
                        ALUCtrl = SLT;
                        
                    end
                    SET_LESS_U: begin
                        ALUCtrl = SLTU;
                        
                    end
                    LOGIC_XOR: begin
                        ALUCtrl = XOR;
                        
                    end
                    SHIFT_RIGHT:
                        if(func7 == 7'b0000000)begin
                            ALUCtrl = SRL;
                            
                        end
                        else if(func7 == 7'b0100000)begin
                            ALUCtrl = SRA;
                            
                        end
                    LOGIC_OR: begin
                        ALUCtrl = OR;
                        
                    end
                    LOGIC_AND: begin
                        ALUCtrl = AND;
                        
                    end
                endcase
            end
            LUI:
            AUIPC:
            LOAD:
            STORE:
            BRANCH: 
            default: 
        endcase

    end





endmodule
