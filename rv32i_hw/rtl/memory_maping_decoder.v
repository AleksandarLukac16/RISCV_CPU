`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 12/21/2026 03:03:07 PM
// Design Name:
// Module Name: memory_maping_decoder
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

module memory_maping_decoder#(
    parameter CLK = 100_000_000,
    parameter BAUD = 115_200
)(
    input clk,
    input rst_n,

    input  [`WIDTH-1:0] address,
    input  [`WIDTH-1:0] data_in,
    output [`WIDTH-1:0] data_out,
    input  [2:0]        mode,
    input               we,

    output [`WIDTH-1:0] ram_address,
    output [`WIDTH-1:0] ram_data_in,
    input  [`WIDTH-1:0] ram_data_out,
    output [2:0]        ram_mode,
    output              ram_we,

    output              uart_tx
    );

    localparam [3:0]        RAM_REGION   = 4'h0;
    localparam [`WIDTH-1:0] UART_TX_ADDR = 32'h1000_0000;

    wire sel_ram  = (address[31:28] == RAM_REGION);
    wire sel_uart = (address[31:2] == UART_TX_ADDR[31:2]);

    assign ram_address = address;
    assign ram_data_in = data_in;
    assign ram_mode    = mode;
    assign ram_we      = we & sel_ram;

    assign data_out = ram_data_out;

    uart_tx_controller #(.CLK(CLK), .BAUD(BAUD)) uart(
        .clk(clk),
        .rst_n(rst_n),
        .we(we & sel_uart),
        .data(data_in[7:0]),
        .tx(uart_tx)
    );

endmodule
