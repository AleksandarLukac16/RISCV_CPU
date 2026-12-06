#include <stdint.h>
#include <stdio.h>
#include "rv32i.hpp"
#include "rv32i_CTRL.hpp"




int main(void)
{

    uint8_t* code;
    uint8_t* data;


    RV32I core(code, data);
    RV32I_CTRL ctrl_unit(&core);
    ctrl_unit.start();
}
