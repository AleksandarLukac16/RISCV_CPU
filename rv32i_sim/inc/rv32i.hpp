#pragma once
#include <stdint.h>
#include "memory.hpp"

#define GPR_CNT 32


//this is abstract of a RV32I core

#define MEM_SIZE 8000
#define OPCODE_MASK ~((~((uint32_t)0))<<7)
#define U_IMM_MASK (~((uint32_t)0))<<12
#define RD_MASK (~((uint32_t)0))<<20>>27<<7
#define NEXT_INSTRUCTION_OFFSET 4;


typedef struct _if_id
{

    uint32_t pc;
    uint32_t ir;

} IF_ID;

typedef struct _id_ex
{
    uint32_t rs1;
    uint32_t rs2;
    uint32_t rd;
    uint32_t funct3;
    uint32_t funct7;
    uint32_t imm;


} ID_EX;

typedef struct _ex_mem
{
    uint32_t rd;



} EX_MEM;



class RV32I
{
    public:

    void fetch();
    void decode();
    void execute();
    void mem();
    void wb();




    protected:


    inline void decode_r_type();
    inline void decode_i_type();
    inline void decode_s_type();
    inline void decode_b_type();
    inline void decode_u_type();
    inline void decode_j_type();


    


    inline uint8_t get_opcode();
    

    private:
    uint32_t ir; // need to make it care about pipeline
    uint32_t x[GPR_CNT];
    uint32_t pc;
    IF_ID if_id;
    ID_EX id_ex;
    Memory<MEM_SIZE> code_cache;
    Memory<MEM_SIZE> data_cache;
    

};


inline void RV32I::decode_r_type()
{
    uint32_t inst = this->if_id.ir;

    this->id_ex.rd     = (inst >> 7)  & 0x1F;
    this->id_ex.funct3 = (inst >> 12) & 0x07;
    this->id_ex.rs1    = (inst >> 15) & 0x1F;
    this->id_ex.rs2    = (inst >> 20) & 0x1F;
    this->id_ex.funct7 = (inst >> 25) & 0x7F;
}

inline void RV32I::decode_i_type()
{
    uint32_t inst = this->if_id.ir;

    this->id_ex.rd     = (inst >> 7)  & 0x1F;
    this->id_ex.funct3 = (inst >> 12) & 0x07;
    this->id_ex.rs1    = (inst >> 15) & 0x1F;
    this->id_ex.imm    = (uint32_t)((int32_t)inst >> 20);
}

inline void RV32I::decode_s_type()
{
    uint32_t inst = this->if_id.ir;

    this->id_ex.funct3 = (inst >> 12) & 0x07;
    this->id_ex.rs1    = (inst >> 15) & 0x1F;
    this->id_ex.rs2    = (inst >> 20) & 0x1F;
    this->id_ex.imm    = (uint32_t)((int32_t)(inst & 0xFE000000) >> 20)
                       | ((inst >> 7) & 0x1F);
}

inline void RV32I::decode_b_type()
{
    uint32_t inst = this->if_id.ir;

    this->id_ex.funct3 = (inst >> 12) & 0x07;
    this->id_ex.rs1    = (inst >> 15) & 0x1F;
    this->id_ex.rs2    = (inst >> 20) & 0x1F;
    this->id_ex.imm    = (uint32_t)((int32_t)(inst & 0x80000000) >> 19)
                       | ((inst << 4)  & 0x800)
                       | ((inst >> 20) & 0x7E0)
                       | ((inst >> 7)  & 0x1E);
}

inline void RV32I::decode_u_type()
{
    uint32_t inst = this->if_id.ir;

    this->id_ex.rd  = (inst >> 7) & 0x1F;
    this->id_ex.imm = inst & 0xFFFFF000;
}

inline void RV32I::decode_j_type()
{
    uint32_t inst = this->if_id.ir;

    this->id_ex.rd  = (inst >> 7) & 0x1F;
    this->id_ex.imm = (uint32_t)((int32_t)(inst & 0x80000000) >> 11)
                    | (inst & 0xFF000)
                    | ((inst >> 9)  & 0x800)
                    | ((inst >> 20) & 0x7FE);
}

inline uint8_t RV32I::get_opcode()
{
    return this->if_id.ir & OPCODE_MASK;
}



