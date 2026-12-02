#include "rv32i.hpp"
#include "opcodes.hpp"

void RV32I::fetch()
{
    this->if_id.ir = this->code_cache.read(this->pc);
    this->if_id.pc = this->pc;
}

void RV32I::decode()
{
    switch (get_opcode())
    {
    case  LUI:
        
        decode_u_type();
        break;

    case  AUIPC:
        decode_u_type();
        break;

    case  JAL:
        decode_j_type();
        break;

    case  JALR:
        decode_i_type();
        break;

    case  BRANCH:
        decode_b_type();
        break;

    case  LOAD:
        decode_i_type();
        break;

    case  STORE:
        decode_s_type();
        break;

    case  OP_IMM:
        decode_i_type();
        break;

    case  OP:
        decode_r_type();
        break;

    case  FENCE:
        /* code */
        break;

    case  SYSTEM:
        /* code */
        break;

    default:
        break;
    }
}

void RV32I::execute()
{
    
}
