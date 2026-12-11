`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/11/2026 03:50:08 PM
// Design Name: 
// Module Name: BRAMmemory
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

module BRAMmemory#(
    parameter integer MEM_DEPTH = 1023,
    localparam integer ADDR_WIDTH = $clog2(MEM_DEPTH + 1)

)(
    input clk,
    input [`WIDTH-1:0] address_portA,
    input [`WIDTH-1:0] address_portB,
    input [`WIDTH-1:0] data_inA,
    input [`WIDTH-1:0] data_inB,
    output reg [`WIDTH-1:0] data_outA,
    output reg [`WIDTH-1:0] data_outB,
    input [2:0] modeA,
    input [2:0] modeB,
    input weA,
    input weB
    );

    localparam [2:0] BYTE = 3'b000;
    localparam [2:0] WORD = 3'b001;
    localparam [2:0] DWORD = 3'b010;

    reg enableA ;
    reg enableB ;

    reg [`WIDTH-1:0] memory [MEM_DEPTH:0]; 
   
    always@(posedge clk)begin 
        //port A

            if(enableA) begin
                if(modeA == BYTE) memory[address_portA[ADDR_WIDTH+1:2]][address_portA[1:0]*8+:8] <= data_inA[7:0];
                else if(modeA == WORD) memory[address_portA[ADDR_WIDTH+1:2]][address_portA[1:0]*8+:16] <= data_inA[15:0];
                else if(modeA == DWORD) memory[address_portA[ADDR_WIDTH+1:2]][31:0] <= data_inA[31:0];
                
            end 
            else begin 
                data_outA <= memory[address_portA[ADDR_WIDTH+1:2]];
            end
    end

    always@(*)begin 
        enableA = weA;
    end

/////////////////////////////////////////////////////////////

    always@(posedge clk) begin 
        //port B

        if(enableB) begin

            if(modeB == BYTE) memory[address_portB[ADDR_WIDTH+1:2]][address_portB[1:0]*8+:8] <= data_inB[7:0];
            else if(modeB == WORD) memory[address_portB[ADDR_WIDTH+1:2]][address_portB[1:0]*8+:16] <= data_inB[15:0];
            else if(modeB == DWORD) memory[address_portB[ADDR_WIDTH+1:2]][31:0] <= data_inB[31:0];
                
        end 
        else begin 
            data_outB <= memory[address_portB[ADDR_WIDTH+1:2]];
        end 
    end


    always@(*)begin 
        enableB = weB;
        if((address_portA[ADDR_WIDTH+1:2] == address_portB[ADDR_WIDTH+1:2] ) && weA && weB )begin
            enableB = 1'b0;
        end
    end







endmodule
