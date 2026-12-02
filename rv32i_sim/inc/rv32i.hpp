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
    inline uint32_t get_imm_u();
    inline uint8_t get_rd();




    private:
    uint32_t ir; // need to make it care about pipeline
    uint32_t x[GPR_CNT];
    uint32_t pc;
    Memory<MEM_SIZE> code_cache;
    Memory<MEM_SIZE> data_cache;
    

};


inline void RV32I::decode_r_type()
{

}

inline void RV32I::decode_i_type()
{
    
}

inline void RV32I::decode_s_type()
{
}

inline void RV32I::decode_b_type()
{
}

inline void RV32I::decode_u_type()
{
}

inline void RV32I::decode_j_type()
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
