`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/09/2026 05:15:15 PM
// Design Name: 
// Module Name: register_file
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

module register_file#
(
    localparam integer ADDR_WIDTH = `REG_ADDR ,
    localparam integer DATA_WIDTH = `WIDTH
)(
    input clk,
    input rst_n,
    input we,
    input [ADDR_WIDTH-1:0] addr_rs1,
    input [ADDR_WIDTH-1:0] addr_rs2,
    input [ADDR_WIDTH-1:0] addr_rd,
    output wire [DATA_WIDTH-1:0] data_rs1,
    output wire [DATA_WIDTH-1:0] data_rs2,
    input [DATA_WIDTH-1:0] data_rd 
    );

    wire [DATA_WIDTH-1:0] data [0:31];
    wire [DATA_WIDTH-1:0] what_reg; 

    genvar i;
    generate
        for(i = 1;i<`WIDTH;i = i + 1)begin : regs_gen 

            register r(
                .clk(clk),
                .rst_n(rst_n),
                .data_out(data[i]),
                .data_in(data_rd),
                .wr(what_reg[i]),
                .inc(1'b0)
            );

        end
    endgenerate

    assign data[0] = 32'b0;
    assign what_reg = decode(we,addr_rd);
    assign data_rs1 = data[addr_rs1];
    assign data_rs2 = data[addr_rs2];


function [DATA_WIDTH-1:0] decode(
    input en,
    input [ADDR_WIDTH-1:0] to_decode
    );

    begin
        assign decode = en << to_decode;
    end

endfunction


endmodule
