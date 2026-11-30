#pragma once

#include <stdint.h>


template <uint32_t MEM_SIZE>
class Memory{

    public:

    uint32_t read(uint32_t*address);
    void write(uint32_t* address,uint32_t data);


    protected:





    private:

    uint8_t mem[MEM_SIZE];


};
