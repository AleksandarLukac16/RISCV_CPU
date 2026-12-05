#pragma once
#include "rv32i.hpp"

//HERE I CONTROL WHOLE CPU , AND RV32I I USE AS COMBINATIONAL UNIT OF THIS 
//CONTROL UNIT




class RV32I_CTRL
{
    public:

    RV32I_CTRL(RV32I*);
    void start();
    
    protected:
    private:

    
    RV32I* core;



};
