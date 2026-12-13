`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/13/2026 12:33:39 PM
// Design Name: 
// Module Name: MUX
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

module MUX#(
    parameter INPUT_OUTPUT_WIDTH = `WIDTH,
    parameter INPUT_CNT = 2
    )
    (
        input [INPUT_OUTPUT_WIDTH*INPUT_CNT-1:0] in ,
        input [$clog2(INPUT_CNT)-1:0] sel,
        output wire [INPUT_OUTPUT_WIDTH-1:0] out 
    );

    assign out = in[sel*INPUT_OUTPUT_WIDTH+:INPUT_OUTPUT_WIDTH];

endmodule
