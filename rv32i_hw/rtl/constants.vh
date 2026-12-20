`define WIDTH 32
`define REG_ADDR 5

`define TYPE_I 3'b000
`define TYPE_S 3'b001
`define TYPE_B 3'b010
`define TYPE_U 3'b011
`define TYPE_J 3'b100


`define ADD  4'b0000
`define SUB  4'b0001
`define SLL  4'b0010
`define SLT  4'b0011
`define SLTU 4'b0100
`define XOR  4'b0101
`define SRL  4'b0110
`define SRA  4'b0111
`define OR   4'b1000
`define AND  4'b1001

`define BYTE_S  3'b000
`define WORD_S  3'b001
`define DWORD   3'b010
`define BYTE_U  3'b100
`define WORD_U  3'b101

`define MUX1_RS1 1'b0
`define MUX1_PC  1'b1

`define MUX2_RS2    1'b0
`define MUX2_SIGNEX 1'b1

`define MUX3_ALUOUT  2'b00
`define MUX3_MEM     2'b01
`define MUX3_PC4     2'b10
`define MUX3_SIGNEX  2'b11
