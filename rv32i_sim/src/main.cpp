#include <stdint.h>
#include <stdio.h>
#include <algorithm>
#include "rv32i.hpp"
#include "rv32i_CTRL.hpp"


int main(int argc, char** argv)
{
    if (argc < 2)
    {
        fprintf(stderr, "usage: %s <program.hex>\n", argv[0]);
        return 1;
    }

    FILE* f = fopen(argv[1], "r");
    if (f == nullptr)
    {
        perror(argv[1]);
        return 1;
    }

    static uint8_t image[std::max(code_cache_size, data_cache_size)] = {};
    uint32_t address = 0;
    uint32_t word;

    while (fscanf(f, "%x", &word) == 1)
    {
        if (address + 4 > sizeof(image))
        {
            fprintf(stderr, "%s does not fit in memory\n", argv[1]);
            fclose(f);
            return 1;
        }

        image[address]     = (uint8_t)word;
        image[address + 1] = (uint8_t)(word >> 8);
        image[address + 2] = (uint8_t)(word >> 16);
        image[address + 3] = (uint8_t)(word >> 24);
        address += 4;
    }

    fclose(f);

    RV32I core(image, image);
    RV32I_CTRL ctrl_unit(&core);
    core.print_data(4096);
    ctrl_unit.start();
}
