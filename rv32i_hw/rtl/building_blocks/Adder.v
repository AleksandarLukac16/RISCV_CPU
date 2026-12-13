`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/13/2026 12:52:28 PM
// Design Name: 
// Module Name: Adder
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

module Adder#(

        parameter OPER_WIDTH = `WIDTH
    
    )
    (
        input [OPER_WIDTH-1:0] a,
        input [OPER_WIDTH-1:0] b,
        output wire [OPER_WIDTH-1:0] result
    );

    assign result = a + b;

endmodule
