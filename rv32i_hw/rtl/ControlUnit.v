`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/13/2026 01:18:40 PM
// Design Name: 
// Module Name: ControlUnit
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

module ControlUnit(

    input           clk,
    input [6:0]     opcode,
    input [14:12]   func3,
    input [31:25]   func7,
    input           zero,
    input           rst_n,//---------------
    output [2:0]    instr_mem_mode,//-------------
    output          instr_mem_write, //------------
    output reg          data_mem_write,//-------------
    output              pc_rst_n,//------------
    output              reg_file_rst_n,//----------
    output reg          reg_file_write,//----------
    output reg [3:0]    alu_ctrl, //--------
    output reg [2:0]    sign_extend_crtl,//---------
    output reg          pc_mux,//----------
    output reg          pc_write,
    output reg          halt,
    output reg          jalr_mux,//--------
    output reg          rs1_mux,//----------
    output reg          rs2_mux,//-----------
    output reg [2:0]    result_mux//------------
    );

    localparam ALU_OPS = 7'b0110011;
    localparam ALU_IOPS = 7'b0010011;
    localparam LUI = 7'b0110111;
    localparam AUIPC = 7'b0010111;
    localparam LOAD = 7'b0000011;
    localparam STORE = 7'b0100011;
    localparam BRANCH = 7'b1100011;
    localparam JAL  =7'b1101111;
    localparam JALR = 7'b1100111;
    localparam SYSTEM = 7'b1110011;
    

    localparam [3:0] ADD  = `ADD;
    localparam [3:0] SUB  = `SUB;
    localparam [3:0] SLL  = `SLL;
    localparam [3:0] SLT  = `SLT;
    localparam [3:0] SLTU = `SLTU;
    localparam [3:0] XOR  = `XOR;
    localparam [3:0] SRL  = `SRL;
    localparam [3:0] SRA  = `SRA;
    localparam [3:0] OR   = `OR;
    localparam [3:0] AND  = `AND;


    localparam [2:0] ARITHMETIC  = 3'b000;
    localparam [2:0] SHIFT_LEFT  = 3'b001;
    localparam [2:0] SET_LESS    = 3'b010;
    localparam [2:0] SET_LESS_U  = 3'b011;
    localparam [2:0] LOGIC_XOR   = 3'b100;
    localparam [2:0] SHIFT_RIGHT = 3'b101;
    localparam [2:0] LOGIC_OR    = 3'b110;
    localparam [2:0] LOGIC_AND   = 3'b111;

    localparam [2:0] BEQ  = 3'b000;
    localparam [2:0] BNE  = 3'b001;
    localparam [2:0] BLT  = 3'b100;
    localparam [2:0] BGE  = 3'b101;
    localparam [2:0] BLTU = 3'b110;
    localparam [2:0] BGEU = 3'b111;

    

    localparam [1:0] FETCH      = 2'b00;
    localparam [1:0] EXECUTE    = 2'b01;
    localparam [1:0] WRITEBACK  = 2'b10;

    assign pc_rst_n = rst_n;
    assign reg_file_rst_n = rst_n;
    assign instr_mem_mode = `DWORD;
    assign instr_mem_write = 1'b0;

    reg [1:0] state = FETCH;
    


    always@(posedge clk , negedge rst_n)begin 
        

        if (!rst_n)begin 
            state <= FETCH;
        end
        else begin 
            

            case (state)
                FETCH:      state <= EXECUTE; 
                EXECUTE:    state <= WRITEBACK;
                WRITEBACK:  state<= FETCH;
                default: state <= FETCH;
            endcase
        end


        
    end



    

    always @(*) begin

        data_mem_write   = 1'b0;
        reg_file_write   = 1'b0;
        alu_ctrl         = ADD;
        sign_extend_crtl = `TYPE_I;
        pc_mux           = 1'b0;
        pc_write         = 1'b0;
        halt             = 1'b0;
        jalr_mux         = 1'b0;
        rs1_mux          = `MUX1_RS1;
        rs2_mux          = `MUX2_RS2;
        result_mux       = `MUX3_ALUOUT;

        if (state == EXECUTE)begin

            pc_write = 1'b1;

            case (opcode)
                ALU_OPS , ALU_IOPS:begin
                    reg_file_write = 1'b1;
                    rs1_mux = `MUX1_RS1;
                    result_mux = `MUX3_ALUOUT;
                    rs2_mux = opcode == ALU_OPS ? `MUX2_RS2 : `MUX2_SIGNEX; 
                        
                    case (func3)
                        ARITHMETIC:begin 
                            alu_ctrl = ADD;
                            if((opcode == ALU_OPS) && (func7 == 7'b0100000))
                                alu_ctrl = SUB;
                        end
                        SHIFT_LEFT: begin
                            alu_ctrl = SLL;
                            
                        end
                        SET_LESS: begin
                            alu_ctrl = SLT;
                            
                        end
                        SET_LESS_U: begin
                            alu_ctrl = SLTU;
                            
                        end
                        LOGIC_XOR: begin
                            alu_ctrl = XOR;
                            
                        end
                        SHIFT_RIGHT:
                            if(func7 == 7'b0000000)begin
                                alu_ctrl = SRL;
                                
                            end
                            else if(func7 == 7'b0100000)begin
                                alu_ctrl = SRA;
                                
                            end
                        LOGIC_OR: begin
                            alu_ctrl = OR;
                            
                        end
                        LOGIC_AND: begin
                            alu_ctrl = AND;
                            
                        end
                    endcase
                end
                LUI:begin
                    reg_file_write = 1'b1;
                    sign_extend_crtl = `TYPE_U;
                    result_mux = `MUX3_SIGNEX;
                end
                AUIPC:begin
                    reg_file_write = 1'b1;
                    sign_extend_crtl = `TYPE_U;
                    rs1_mux = `MUX1_PC;
                    rs2_mux = `MUX2_SIGNEX;
                    alu_ctrl = ADD;
                    result_mux = `MUX3_ALUOUT;
                end
                LOAD:begin
                    sign_extend_crtl = `TYPE_I;
                    rs1_mux = `MUX1_RS1;
                    rs2_mux = `MUX2_SIGNEX;
                    alu_ctrl = ADD;
                    result_mux = `MUX3_MEM;
                end
                STORE:begin
                    data_mem_write = 1'b1;
                    sign_extend_crtl = `TYPE_S;
                    rs1_mux = `MUX1_RS1;
                    rs2_mux = `MUX2_SIGNEX;
                    alu_ctrl = ADD;
                end
                BRANCH:begin
                    sign_extend_crtl = `TYPE_B;
                    rs1_mux = `MUX1_RS1;
                    rs2_mux = `MUX2_RS2;
                    case (func3)
                        BEQ:begin
                            alu_ctrl = SUB;
                            pc_mux = zero;
                        end
                        BNE:begin
                            alu_ctrl = SUB;
                            pc_mux = !zero;
                        end
                        BLT:begin
                            alu_ctrl = SLT;
                            pc_mux = !zero;
                        end
                        BGE:begin
                            alu_ctrl = SLT;
                            pc_mux = zero;
                        end
                        BLTU:begin
                            alu_ctrl = SLTU;
                            pc_mux = !zero;
                        end
                        BGEU:begin
                            alu_ctrl = SLTU;
                            pc_mux = zero;
                        end
                        default: ;
                    endcase
                end
                JAL:begin
                    reg_file_write = 1'b1;
                    sign_extend_crtl = `TYPE_J;
                    rs1_mux = `MUX1_PC;
                    rs2_mux = `MUX2_SIGNEX;
                    alu_ctrl = ADD;
                    result_mux = `MUX3_PC4;
                    pc_mux = 1'b1;
                end
                JALR:begin
                    reg_file_write = 1'b1;
                    sign_extend_crtl = `TYPE_I;
                    rs1_mux = `MUX1_RS1;
                    rs2_mux = `MUX2_SIGNEX;
                    alu_ctrl = ADD;
                    result_mux = `MUX3_PC4;
                    pc_mux = 1'b1;
                    jalr_mux = 1'b1;
                end
                SYSTEM:begin
                    if(func3 == 3'b000) begin
                        halt = 1'b1;
                        pc_write = 1'b0;
                    end
                end
                default: ;
            endcase

        end
        else if (state == WRITEBACK)begin

            if(opcode == LOAD) begin
                reg_file_write = 1'b1;
                result_mux = `MUX3_MEM;
                rs2_mux = `MUX2_SIGNEX;
            end

        end

    end





endmodule
