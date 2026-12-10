`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/10/2026 06:39:46 PM
// Design Name: 
// Module Name: register_file_tb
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


module register_file_tb;


    reg clk = 1'b0;
    reg we = 1'b0;
    reg rst_n = 1'b1;
    integer i;
    integer k;
    reg [4:0]adr1 ; 
    reg [4:0]adr2 ; 
    reg [4:0]adr_rd ; 

    reg [31:0] data_in = { 32 {~1'b0}};
    wire [31:0] data_out_rs1;
    wire [31:0] data_out_rs2;


    register_file refile(
            .clk(clk),
            .rst_n(rst_n),
            .addr_rs1(adr1),
            .addr_rs2(adr2),
            .addr_rd(adr_rd),
            .data_rs1(data_out_rs1),
            .data_rs2(data_out_rs2),
            .data_rd(data_in),
            .we(we)
        );

    initial begin
        
        we = 1'b0;
        rst_n = 1'b0;
        #5
        rst_n = 1'b1;

        for (i =0 ;i<32;i = i + 1)begin
            
            @(negedge clk)begin 
                adr1= i;
                adr_rd = i;
                we = 1'b1;

            end

            @(negedge clk)begin 
                we = 1'b0;
                $display("data output rs1 %h" , data_out_rs1);
            end

            @(negedge clk)begin 
                adr2= i;
                we = 1'b1;

            end

            @(negedge clk)begin 
                we = 1'b0;
                $display("data output rs2 %h" , data_out_rs2);
                $display("Both in same time %h , %h" , data_out_rs1 , data_out_rs2);
            end

            @(negedge clk)begin 

                $display("we now 0");
                data_in = 0;

            end

            @(negedge clk)begin 
                we = 1;
                data_in = { 32 {~1'b0}};
                $display("Both in same time %h , %h" , data_out_rs1 , data_out_rs2);

            end




            $display("Iterator %d" , i);


        end

        $finish;
    end

    initial begin 
        forever #5 clk = ~clk;
    end


endmodule
