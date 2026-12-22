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
    parameter integer MEM_DEPTH = 2047,
    parameter INIT_FILE = "",
    parameter integer ADDR_WIDTH = $clog2(MEM_DEPTH + 1)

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

    localparam [2:0] BYTE_S = `BYTE_S;
    localparam [2:0] WORD_S = `WORD_S;
    localparam [2:0] DWORD = `DWORD;
    localparam [2:0] BYTE_U = `BYTE_U;
    localparam [2:0] WORD_U = `WORD_U;

    reg enableA ;
    reg enableB ;

    reg [3:0]        beA;
    reg [3:0]        beB;
    reg [`WIDTH-1:0] wdataA;
    reg [`WIDTH-1:0] wdataB;

    reg [`WIDTH-1:0] memory [MEM_DEPTH:0];

    initial begin
        if(INIT_FILE != "") $readmemh(INIT_FILE, memory);
    end

    wire [ADDR_WIDTH+1:2] portA_addr = address_portA[ADDR_WIDTH+1:2];
    wire [ADDR_WIDTH+1:2] portB_addr = address_portB[ADDR_WIDTH+1:2];
    reg [`WIDTH-1:0] outA;
    reg [`WIDTH-1:0] outB;

    wire [7:0]  byteA = outA[address_portA[1:0]*8+:8];
    wire [15:0] halfA = outA[address_portA[1]*16+:16];
    wire [7:0]  byteB = outB[address_portB[1:0]*8+:8];
    wire [15:0] halfB = outB[address_portB[1]*16+:16];
   
    always@(posedge clk)begin 
        //port A

        if(beA[0]) memory[portA_addr][7:0]   <= wdataA[7:0];
        if(beA[1]) memory[portA_addr][15:8]  <= wdataA[15:8];
        if(beA[2]) memory[portA_addr][23:16] <= wdataA[23:16];
        if(beA[3]) memory[portA_addr][31:24] <= wdataA[31:24];

        if(beA == 4'b0000) outA <= memory[portA_addr];
    end

    always@(*)begin
        beA    = 4'b0000;
        wdataA = data_inA;
        if(enableA) begin
            if(modeA == BYTE_S || modeA == BYTE_U) begin
                wdataA = {4{data_inA[7:0]}};
                case (address_portA[1:0])
                    2'b00: beA = 4'b0001;
                    2'b01: beA = 4'b0010;
                    2'b10: beA = 4'b0100;
                    2'b11: beA = 4'b1000;
                endcase
            end
            else if(modeA == WORD_S || modeA == WORD_U) begin
                wdataA = {2{data_inA[15:0]}};
                case (address_portA[1])
                    1'b0: beA = 4'b0011;
                    1'b1: beA = 4'b1100;
                endcase
            end
            else
                beA = 4'b1111;
        end
    end

    always@(*)begin 
        enableA = weA;
        data_outA = outA;
        if(modeA == BYTE_S) data_outA = {{24{byteA[7]}},byteA};
        if(modeA == WORD_S) data_outA = {{16{halfA[15]}},halfA};
        if(modeA == BYTE_U) data_outA = {24'b0,byteA};
        if(modeA == WORD_U) data_outA = {16'b0,halfA};
    end

/////////////////////////////////////////////////////////////

    always@(posedge clk) begin 
        //port B

        if(beB[0]) memory[portB_addr][7:0]   <= wdataB[7:0];
        if(beB[1]) memory[portB_addr][15:8]  <= wdataB[15:8];
        if(beB[2]) memory[portB_addr][23:16] <= wdataB[23:16];
        if(beB[3]) memory[portB_addr][31:24] <= wdataB[31:24];

        if(beB == 4'b0000) outB <= memory[portB_addr];
    end

    always@(*)begin
        beB    = 4'b0000;
        wdataB = data_inB;
        if(enableB) begin
            if(modeB == BYTE_S || modeB == BYTE_U) begin
                wdataB = {4{data_inB[7:0]}};
                case (address_portB[1:0])
                    2'b00: beB = 4'b0001;
                    2'b01: beB = 4'b0010;
                    2'b10: beB = 4'b0100;
                    2'b11: beB = 4'b1000;
                endcase
            end
            else if(modeB == WORD_S || modeB == WORD_U) begin
                wdataB = {2{data_inB[15:0]}};
                case (address_portB[1])
                    1'b0: beB = 4'b0011;
                    1'b1: beB = 4'b1100;
                endcase
            end
            else
                beB = 4'b1111;
        end
    end


    always@(*)begin 
        enableB = weB;
        if((portA_addr == portB_addr ) && weA && weB )begin
            enableB = 1'b0;
        end
    end

    always@(*)begin
        data_outB = outB;
        if(modeB == BYTE_S) data_outB = {{24{byteB[7]}},byteB};
        if(modeB == WORD_S) data_outB = {{16{halfB[15]}},halfB};
        if(modeB == BYTE_U) data_outB = {24'b0,byteB};
        if(modeB == WORD_U) data_outB = {16'b0,halfB};
    end







endmodule
