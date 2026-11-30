#pragma once
#include <stdint.h>
#include "memory.hpp"

#define GPR_CNT 32


//this is abstract of a RV32I core

#define MEM_SIZE 8000
#define OPCODE_MASK ~((~((uint32_t)0))<<7)


class RV32I
{
    public:

    void fetch();
    void decode();
    void execute();
    void mem();
    void wb();




    protected:

    inline uint8_t get_opcode();




    private:
    uint32_t ir;
    uint32_t x[GPR_CNT];
    uint32_t pc;
    Memory<MEM_SIZE> code_cache;
    Memory<MEM_SIZE> data_cache;
    

};

inline uint8_t RV32I::get_opcode()
{
    return this->ir & OPCODE_MASK;
}