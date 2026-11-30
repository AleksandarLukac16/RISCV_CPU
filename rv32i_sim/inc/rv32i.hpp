#pragma once
#include <stdint.h>
#include "memory.hpp"

#define GPR_CNT 32


//this is abstract of a RV32I core

#define MEM_SIZE 8000

class RV32I
{
    public:

    void fetch();
    void decode();
    void execute();
    void mem();
    void wb();




    protected:




    private:
    uint32_t ir;
    uint32_t x[GPR_CNT];
    Memory<MEM_SIZE> code_cache;
    Memory<MEM_SIZE> data_cache;
    

};
