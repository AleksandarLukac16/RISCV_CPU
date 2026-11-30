#pragma once
#include <stdint.h>
#include "memory.hpp"

#define GPR_CNT 32


//this is abstract of a RV32I core

#define MEM_SIZE 8000
#define OPCODE_MASK ~((~((uint32_t)0))<<7)
#define U_IMM_MASK (~((uint32_t)0))<<12
#define RD_MASK (~((uint32_t)0))<<20>>27<<7


class RV32I
{
    public:

    void fetch();
    void decode();
    void execute();
    void mem();
    void wb();




    protected:


    inline void lui();
    inline void auipc();
    inline void jal();


    inline uint8_t get_opcode();
    inline uint32_t get_imm_u();
    inline uint8_t get_rd();




    private:
    uint32_t ir;
    uint32_t x[GPR_CNT];
    uint32_t pc;
    Memory<MEM_SIZE> code_cache;
    Memory<MEM_SIZE> data_cache;
    

};

inline void RV32I::lui()
{
    this->x[get_rd()] = get_imm_u() << 12;
}

inline void RV32I::auipc()
{
    this->x[get_rd()] = (get_imm_u()<<12) + this->pc;
}

inline void RV32I::jal()
{
    
}

inline uint8_t RV32I::get_opcode()
{
    return this->ir & OPCODE_MASK;
}


//returns imm part of instruction for u-type instructions
inline uint32_t RV32I::get_imm_u()
{
    return (this->ir & U_IMM_MASK) >> 12;
}

inline uint8_t RV32I::get_rd()
{
    return (this->ir & RD_MASK) >> 7;
}
