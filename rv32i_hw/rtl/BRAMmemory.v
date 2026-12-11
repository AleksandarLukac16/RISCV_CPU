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
    localparam integer ADR = `WIDTH,
    localparam integer MEM_DEPTH = 1023
    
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

    localparam [1:0] BYTE = 3'b00;
    localparam [1:0] WORD = 3'b01;
    localparam [1:0] DWORD = 3'b10;

    reg enableA = 1'b1;
    reg enableB = 1'b1;

    reg [`WIDTH-1:0] memory [MEM_DEPTH:0]; 
   
    always@(posedge clk)begin 
        //port A
            write_to_mem(
                enableA,
                modeA,
                address_portA,
                data_inA);
    end

    always@(*)begin 
        enableA = weA;
    end

/////////////////////////////////////////////////////////////

    always@(posedge clk) begin 
        //port B
        write_to_mem(
            enableB,
            modeB,
            address_portB,
            data_inB
        );
    end


    always@(*)begin 
        enableB = weB;
        if((address_portA[`WIDTH-1:2] == address_portB[`WIDTH-1:2] ) && weA && weB )begin // need to fix this addresses
            enableB = 1'b0;
        end
    end


task write_to_mem(
    input enable , 
    input [2:0] mode ,
    input [`WIDTH-1:0] address,
    input [`WIDTH-1:0] data);

            if(enable)begin 
                if(mode == BYTE) memory[address][7:0] <= data[7:0];
                else if(mode == WORD) memory[address][15:0] <= data[15:0];
                else if(mode == DWORD) memory[address][31:0] <= data[31:0];
            end

 endtask


endmodule
