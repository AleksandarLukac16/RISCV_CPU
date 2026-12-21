`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/21/2026 02:21:54 PM
// Design Name: 
// Module Name: uart_tx_controller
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

module uart_tx_controller#
(
    parameter CLK = 100_000_000,
    parameter BAUD = 115_200
) (
    input               clk , 
    input               rst_n ,
    input               we ,
    input [7:0]         data,
    output reg          tx
    );

    localparam GOAL = CLK / BAUD;
    localparam READY = 1'b1;
    localparam BUSY = 1'b0;


    reg [9:0]               shift_buffer;
    reg [$clog2(GOAL)-1:0]  cnt;
    reg [3:0]               bit_index;
    reg                     state;               

    always @(posedge clk , negedge rst_n) begin

        if(!rst_n)begin 
            tx <= 1'b1;
            state <= READY;
        end else begin 
            if (state == READY)begin 
                tx <= 1'b1;
                if (we) begin 
                    shift_buffer <= {1'b1,data,1'b0};
                    state <= BUSY;
                    cnt<= 0;
                    bit_index <= 0;
                end

            end else begin 
                tx <= shift_buffer[0];
                if (cnt == GOAL - 1)begin 
                    cnt <= 0;
                    shift_buffer <= {1'b1,shift_buffer[9:1]};
                    if (bit_index == 9) state <= READY;
                    else bit_index <= bit_index + 1 ;
                    
                end else begin 
                    cnt <= cnt + 1;
                end
            end


        end 
        
    end














endmodule
