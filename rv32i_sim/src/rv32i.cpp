#include "rv32i.hpp"
#include "opcodes.hpp"

void RV32I::fetch()
{
    //here i take jump or just increment pc
    this->if_id[!state_pointer].ir = this->code_cache.read(this->pc);
    this->if_id[!state_pointer].pc = this->pc;
}

void RV32I::decode()
{
    switch (get_opcode())
    {
    case  LUI:
        
        decode_u_type();
        instruction = RV32I::lui;
        break;

    case  AUIPC:
        decode_u_type();
        instruction = RV32I::auipc;
        break;

    case  JAL:
        decode_j_type();
        instruction = RV32I::jal;
        break;

    case  JALR:
        decode_i_type();
        instruction = RV32I::jalr;
        break;

    case  BRANCH:
        decode_b_type();
        instruction = RV32I::branch;

    case  LOAD:
        decode_i_type();
        instruction = RV32I::load;
        break;

    case  STORE:
        decode_s_type();
        instruction = RV32I::store;
        break;

    case  OP_IMM:
        decode_i_type();
        instruction = RV32I::op_imm;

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
    this->if_id[state_pointer].pass(&this->id_ex[!state_pointer]);
}

void RV32I::execute()
{
    //terms given by control unit
    instruction();
}

void RV32I::mem()
{
    uint32_t address = this->ex_mem[state_pointer].alu_out;

    if(this->ex_mem[state_pointer].opcode == LOAD)
    {
        switch (this->ex_mem[state_pointer].funct3)
        {
        case 0:
            this->mem_wb[!state_pointer].mem_out = (uint32_t)(int8_t)this->data_cache.read(address);
            break;
        case 1:
            this->mem_wb[!state_pointer].mem_out = (uint32_t)(int16_t)(this->data_cache.read(address)
                                                 | this->data_cache.read(address + 1) << 8);
            break;
        case 2:
            this->mem_wb[!state_pointer].mem_out = this->data_cache.read(address)
                                                 | this->data_cache.read(address + 1) << 8
                                                 | this->data_cache.read(address + 2) << 16
                                                 | this->data_cache.read(address + 3) << 24;
            break;
        case 4:
            this->mem_wb[!state_pointer].mem_out = this->data_cache.read(address);
            break;
        case 5:
            this->mem_wb[!state_pointer].mem_out = this->data_cache.read(address)
                                                 | this->data_cache.read(address + 1) << 8;
            break;
        default:
            break;
        }
    }else if (this->ex_mem[state_pointer].opcode == STORE)
    {
        uint32_t data = this->x[this->ex_mem[state_pointer].rs2];

        switch (this->ex_mem[state_pointer].funct3)
        {
        case 0:
            this->data_cache.write(address, data);
            break;
        case 1:
            this->data_cache.write(address, data);
            this->data_cache.write(address + 1, data >> 8);
            break;
        case 2:
            this->data_cache.write(address, data);
            this->data_cache.write(address + 1, data >> 8);
            this->data_cache.write(address + 2, data >> 16);
            this->data_cache.write(address + 3, data >> 24);
            break;
        default:
            break;
        }
    }

    this->ex_mem[state_pointer].pass(&this->mem_wb[!state_pointer]);
}

void RV32I::wb()
{

}

void _if_id::pass(Passable *next)
{
    ID_EX *id_ex = static_cast<ID_EX *>(next);

    id_ex->pc     = this->pc;
    id_ex->opcode = this->ir & OPCODE_MASK;
}

void _id_ex::pass(Passable *next)
{
    EX_MEM *ex_mem = static_cast<EX_MEM *>(next);

    ex_mem->pc     = this->pc;
    ex_mem->rs1    = this->rs1;
    ex_mem->rs2    = this->rs2;
    ex_mem->rd     = this->rd;
    ex_mem->funct3 = this->funct3;
    ex_mem->funct7 = this->funct7;
    ex_mem->imm    = this->imm;
    ex_mem->opcode = this->opcode;
}

void _ex_mem::pass(Passable *next)
{
    MEM_WB *mem_wb = static_cast<MEM_WB *>(next);

    mem_wb->pc      = this->pc;
    mem_wb->rd      = this->rd;
    mem_wb->alu_out = this->alu_out;
    mem_wb->rs2     = this->rs2;
    mem_wb->rs1     = this->rs1;
}

void _mem_wb::pass(Passable *)
{

}
