`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/20/2026 06:31:30 PM
// Design Name: 
// Module Name: alu_tb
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

module alu_tb;

wire zero;
wire [`WIDTH-1:0] result;
reg [`WIDTH-1:0] src_a;
reg [`WIDTH-1:0] src_b;
reg [3:0] op;



ALU dut (.srcA(src_a),.srcB(src_b),.alu_op(op),.result(result),.zero(zero));



task alu_operation (
    input [`WIDTH-1:0] srcA, 
    input [`WIDTH-1:0] srcB,
    input [3:0] alu_op ,
    input [`WIDTH-1:0] expected
); begin 

    op = alu_op;
    src_a = srcA;
    src_b = srcB;
    #1;
    if(result !==expected) begin 
        $display("FAILED OPERATION..... op = %x , a = %x , b = %x" ,op,src_a,src_b);
        $finish;
    end
    if(result === 0 && zero !== 1'b1) begin 
        $display("FAILED ZERO..... op = %x , a = %x , b = %x" ,op,src_a,src_b);
        $finish;
    end
    if(result !== 0 && zero === 1'b1) begin 
        $display("FAILED ZERO..... op = %x , a = %x , b = %x" ,op,src_a,src_b);
        $finish;
    end

end

endtask

integer  i ;
reg [`WIDTH-1:0] a;
reg [`WIDTH-1:0] b;

initial begin
    
    

    for (i =0 ;i<1000;i= i+1)begin 

        a = $random;
        b = $random;

        alu_operation(a, b, `ADD,  a + b);
        alu_operation(a, b, `SUB,  a - b);
        alu_operation(a, b, `SLL,  a << b[4:0]);
        alu_operation(a, b, `SLT,  ($signed(a) < $signed(b)) ? 32'd1 : 32'd0);
        alu_operation(a, b, `SLTU, (a < b) ? 32'd1 : 32'd0);
        alu_operation(a, b, `XOR,  a ^ b);
        alu_operation(a, b, `SRL,  a >> b[4:0]);
        alu_operation(a, b, `SRA,  $signed(a) >>> b[4:0]);
        alu_operation(a, b, `OR,   a | b);
        alu_operation(a, b, `AND,  a & b);

        alu_operation(a, a,  `SUB,  32'h0);
        alu_operation(a, -a, `ADD,  32'h0);
        alu_operation(a, a,  `XOR,  32'h0);
        alu_operation(a, ~a, `AND,  32'h0);
        alu_operation(32'h0, 32'h0, `OR, 32'h0);
        alu_operation(a, a,  `SLT,  32'h0);
        alu_operation(a, a,  `SLTU, 32'h0);
        alu_operation(32'h0, b, `SLL, 32'h0);
        alu_operation(32'h0, b, `SRL, 32'h0);
        alu_operation(32'h0, b, `SRA, 32'h0);
    end


    $display("ALL TESTS PASSED");
    $finish;

end







endmodule
