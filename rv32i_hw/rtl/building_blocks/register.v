`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/09/2026 04:18:34 PM
// Design Name: 
// Module Name: register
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


module register#(
    parameter integer WIDTH = `WIDTH
)(
    input clk , 
    input rst_n ,
    input wr,
    input inc,
    input wire [WIDTH-1:0] data_in,
    output reg [WIDTH-1:0] data_out
    );


    reg [WIDTH-1:0] data_next;

    // control logic 

    always @(posedge clk , negedge rst_n) begin
        if(!rst_n)begin
            data_out <= {WIDTH {1'b0}};
        end
        else begin 
            data_out <= data_next;
        end

        
    end

    //combinational logic

    always @(*) begin
        data_next = data_out;
        if(wr)begin
            data_next = data_in;
         end 
         else if (inc) begin 
            data_next = data_out + 1;
         end
    end


endmodule
