#include "rv32i.hpp"
#include "opcodes.hpp"

void RV32I::fetch()
{
    this->ir = code_cache.read(this->pc);
}

void RV32I::decode()
{
    switch (get_opcode())
    {
    case  LUI:
        /* code */
        break;

    case  AUIPC:
        /* code */
        break;

    case  JAL:
        /* code */
        break;

    case  JALR:
        /* code */
        break;

    case  BRANCH:
        /* code */
        break;

    case  LOAD:
        /* code */
        break;

    case  STORE:
        /* code */
        break;

    case  OP_IMM:
        /* code */
        break;

    case  OP:
        /* code */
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

