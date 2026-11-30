#pragma once

#include <stdint.h>


template <uint32_t MEM_SIZE>
class Memory{

    public:

    uint32_t read(uint32_t address);
    void write(uint32_t address,uint32_t data);


    protected:





    private:

    uint8_t mem[MEM_SIZE];


};

template <uint32_t MEM_SIZE>
inline uint32_t Memory<MEM_SIZE>::read(uint32_t address)
{
    return mem[address];
}

template <uint32_t MEM_SIZE>
inline void Memory<MEM_SIZE>::write(uint32_t address, uint32_t data)
{
    mem[address] = data;
}
