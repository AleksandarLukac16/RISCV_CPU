`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 12/21/2026 08:54:23 PM
// Design Name:
// Module Name: CPU_tb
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


module CPU_tb(

    );

    reg  clk = 1'b0;
    reg  rst_n = 1'b0;
    wire halt;
    wire uart_tx;

    CPUCore #(.INIT_FILE("/home/aco/RISC-V/rv32i_sim/isa_tests/build/add.hex")) cpu(
        .clk(clk),
        .rst_n(rst_n),
        .halt(halt),
        .uart_tx(uart_tx)
    );

    always #5 clk = ~clk;

    initial begin
        repeat (3) @(negedge clk);
        rst_n = 1'b1;
    end

    initial begin
        #1000000;
        $display("TIMEOUT at pc = %h", cpu.pc);
        $finish;
    end

endmodule
