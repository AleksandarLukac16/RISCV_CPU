`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 12/20/2026 03:58:54 PM
// Design Name:
// Module Name: CPUCore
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

module CPUCore#(
    parameter INIT_FILE = "/home/aco/RISC-V/rv32i_sim/isa_tests/build/uart.hex"
)(
    input clk,
    output halt,
    output uart_tx
    );

    wire [`WIDTH-1:0] pc;
    wire [`WIDTH-1:0] pc_next;
    wire [`WIDTH-1:0] pc_plus4;
    wire [`WIDTH-1:0] pc_plus_imm;
    wire [`WIDTH-1:0] pc_target;
    wire [`WIDTH-1:0] instr;
    wire [`WIDTH-1:0] imm;
    wire [`WIDTH-1:0] rs1_data;
    wire [`WIDTH-1:0] rs2_data;
    wire [`WIDTH-1:0] alu_src_a;
    wire [`WIDTH-1:0] alu_src_b;
    wire [`WIDTH-1:0] alu_result;
    wire [`WIDTH-1:0] mem_data;
    wire [`WIDTH-1:0] result;
    wire              zero;

    wire [`WIDTH-1:0] ram_address;
    wire [`WIDTH-1:0] ram_data_in;
    wire [`WIDTH-1:0] ram_data_out;
    wire [2:0]        ram_mode;
    wire              ram_we;

    wire [2:0] instr_mem_mode;
    wire       instr_mem_write;
    wire       data_mem_write;
    wire       pc_rst_n;
    wire       reg_file_rst_n;
    wire       reg_file_write;
    wire [3:0] alu_ctrl;
    wire [2:0] sign_extend_crtl;
    wire       pc_mux;
    wire       pc_write;
    wire       jalr_mux;
    wire       rs1_mux;
    wire       rs2_mux;
    wire [2:0] result_mux;

    reg  [3:0] por_cnt = 4'd0;
    wire       rst_n = &por_cnt;


    wire cpu_clk ;
    wire locked ;

    clk_wiz_0 clk_gen(.clk_in1(clk),.clk_out1(cpu_clk),.locked(locked));

    always @(posedge cpu_clk)
        if (!locked) por_cnt <= 4'd0;
        else if (!rst_n) por_cnt <= por_cnt + 1'b1;

    ControlUnit ctrl_unit(
        .clk(cpu_clk),
        .opcode(instr[6:0]),
        .func3(instr[14:12]),
        .func7(instr[31:25]),
        .zero(zero),
        .rst_n(rst_n),
        .instr_mem_mode(instr_mem_mode),
        .instr_mem_write(instr_mem_write),
        .data_mem_write(data_mem_write),
        .pc_rst_n(pc_rst_n),
        .reg_file_rst_n(reg_file_rst_n),
        .reg_file_write(reg_file_write),
        .alu_ctrl(alu_ctrl),
        .sign_extend_crtl(sign_extend_crtl),
        .pc_mux(pc_mux),
        .pc_write(pc_write),
        .halt(halt),
        .jalr_mux(jalr_mux),
        .rs1_mux(rs1_mux),
        .rs2_mux(rs2_mux),
        .result_mux(result_mux)
    );

    register pc_reg(
        .clk(cpu_clk),
        .rst_n(pc_rst_n),
        .wr(pc_write),
        .inc(1'b0),
        .data_in(pc_next),
        .data_out(pc)
    );

    BRAMmemory #(.INIT_FILE(INIT_FILE)) mem(
        .clk(cpu_clk),
        .address_portA(pc),
        .address_portB(ram_address),
        .data_inA({`WIDTH{1'b0}}),
        .data_inB(ram_data_in),
        .data_outA(instr),
        .data_outB(ram_data_out),
        .modeA(instr_mem_mode),
        .modeB(ram_mode),
        .weA(instr_mem_write),
        .weB(ram_we)
    );

    memory_maping_decoder #(.CLK(50_000_000)) decoder(
        .clk(cpu_clk),
        .rst_n(rst_n),
        .address(alu_result),
        .data_in(rs2_data),
        .data_out(mem_data),
        .mode(instr[14:12]),
        .we(data_mem_write),
        .ram_address(ram_address),
        .ram_data_in(ram_data_in),
        .ram_data_out(ram_data_out),
        .ram_mode(ram_mode),
        .ram_we(ram_we),
        .uart_tx(uart_tx)
    );

    register_file reg_file(
        .clk(cpu_clk),
        .rst_n(reg_file_rst_n),
        .we(reg_file_write),
        .rs1(instr[19:15]),
        .rs2(instr[24:20]),
        .rd(instr[11:7]),
        .data_rs1(rs1_data),
        .data_rs2(rs2_data),
        .data_rd(result)
    );

    SignExtend sign_extend(
        .immed(instr[31:7]),
        .op(sign_extend_crtl),
        .result(imm)
    );

    MUX #(.INPUT_CNT(2)) rs1_sel(
        .in({pc, rs1_data}),
        .sel(rs1_mux),
        .out(alu_src_a)
    );

    MUX #(.INPUT_CNT(2)) rs2_sel(
        .in({imm, rs2_data}),
        .sel(rs2_mux),
        .out(alu_src_b)
    );

    ALU alu(
        .srcA(alu_src_a),
        .srcB(alu_src_b),
        .alu_op(alu_ctrl),
        .result(alu_result),
        .zero(zero)
    );

    Adder pc_inc(
        .a(pc),
        .b(32'd4),
        .result(pc_plus4)
    );

    Adder branch_adder(
        .a(pc),
        .b(imm),
        .result(pc_plus_imm)
    );

    MUX #(.INPUT_CNT(2)) jalr_sel(
        .in({{alu_result[`WIDTH-1:1], 1'b0}, pc_plus_imm}),
        .sel(jalr_mux),
        .out(pc_target)
    );

    MUX #(.INPUT_CNT(2)) pc_sel(
        .in({pc_target, pc_plus4}),
        .sel(pc_mux),
        .out(pc_next)
    );

    MUX #(.INPUT_CNT(4)) result_sel(
        .in({imm, pc_plus4, mem_data, alu_result}),
        .sel(result_mux[1:0]),
        .out(result)
    );

`ifndef SYNTHESIS
    wire [`WIDTH-1:0] gp = reg_file.regs_gen[3].r.data_out;
    integer k;

    always @(posedge cpu_clk) begin
        if(halt) begin
            if(gp == 1)
                $display("PASS: gp = %0d , ecall at pc = %h", gp, pc);
            else
                $display("FAIL: test %0d failed , gp = %h , ecall at pc = %h", gp >> 1, gp, pc);
            for (k = 0; k < 32; k = k + 1)
                $display("x%0d = %h", k, reg_file.data[k]);
            $finish;
        end
    end
`endif

endmodule
