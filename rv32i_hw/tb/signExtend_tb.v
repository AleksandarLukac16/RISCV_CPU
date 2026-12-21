`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/21/2026 12:37:38 PM
// Design Name: 
// Module Name: signExtend_tb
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

module signExtend_tb;


reg     [`WIDTH-1:0]    in;
reg     [2:0]           op;
wire    [`WIDTH-1:0]    result;

integer i;
reg     [`WIDTH-1:0]    instr;


SignExtend dut(.immed(in[31:7]),.op(op),.result(result));


task immedOp (
    input [`WIDTH-1:0] instruction,
    input [2:0] immed_op,
    input [`WIDTH-1:0] expected
); begin

    in = instruction;
    op = immed_op;
    #1;
    if(result !== expected) begin
        $display("FAILED IMMEDIATE..... op = %x , instr = %x , result = %x , expected = %x" ,op,in,result,expected);
        $finish;
    end

end

endtask


initial begin

    for (i =0 ;i<1000;i= i+1)begin

        instr = $random;

        immedOp(instr, `TYPE_I, {{20{instr[31]}}, instr[31:20]});
        immedOp(instr, `TYPE_S, {{20{instr[31]}}, instr[31:25], instr[11:7]});
        immedOp(instr, `TYPE_B, {{20{instr[31]}}, instr[7], instr[30:25], instr[11:8], 1'b0});
        immedOp(instr, `TYPE_U, {instr[31:12], 12'h000});
        immedOp(instr, `TYPE_J, {{12{instr[31]}}, instr[19:12], instr[20], instr[30:21], 1'b0});

        
    end

    immedOp(32'hFFF00093, `TYPE_I, 32'hFFFFFFFF);
    immedOp(32'h7FF00093, `TYPE_I, 32'h000007FF);
    immedOp(32'hFE20AE23, `TYPE_S, 32'hFFFFFFFC);
    immedOp(32'hFE000CE3, `TYPE_B, 32'hFFFFFFF8);
    immedOp(32'h00209863, `TYPE_B, 32'h00000010);
    immedOp(32'h123450B7, `TYPE_U, 32'h12345000);
    immedOp(32'hFFDFF06F, `TYPE_J, 32'hFFFFFFFC);
    immedOp(32'h0080006F, `TYPE_J, 32'h00000008);


    $display("ALL TESTS PASSED");
    $finish;

end





endmodule
