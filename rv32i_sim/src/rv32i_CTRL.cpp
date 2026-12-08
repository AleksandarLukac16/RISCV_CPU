#include "rv32i_CTRL.hpp"

RV32I_CTRL::RV32I_CTRL(RV32I *c)
{
    this->core = c;
}

void RV32I_CTRL::start()
{
    while(1)
    {
        this->core->fetch();
        this->core->change_state_pointer();
        this->core->decode();
        this->core->change_state_pointer();
        this->core->execute();
        this->core->change_state_pointer();
        this->core->mem();
        this->core->change_state_pointer();
        this->core->wb();
        this->core->change_state_pointer();
        
    }
        
}
