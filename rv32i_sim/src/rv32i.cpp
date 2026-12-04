#include "rv32i.hpp"
#include "opcodes.hpp"

void RV32I::fetch()
{
    if(take_branch == TAKE)
    {
        this->pc_if[state_pointer].pc = this->ex_mem[state_pointer].target_pc;
        take_branch = NO_TAKE;
    }

    uint32_t pc = this->pc_if[state_pointer].pc;

    this->if_id[!state_pointer].ir = this->code_cache.read(pc);

    this->pc_if[!state_pointer].pc = pc + NEXT_INSTRUCTION_OFFSET;
    this->pc_if[state_pointer].pass(&this->if_id[!state_pointer]);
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

    this->id_ex[state_pointer].pass(&this->ex_mem[!state_pointer]);
}

void RV32I::mem()
{
    uint32_t address = this->ex_mem[state_pointer].alu_out;

    if(this->ex_mem[state_pointer].opcode == LOAD)
    {
        uint32_t word = this->data_cache.read(address);

        switch (this->ex_mem[state_pointer].funct3)
        {
        case 0:
            this->mem_wb[!state_pointer].mem_out = (uint32_t)(int8_t)(word & 0xFF);
            break;
        case 1:
            this->mem_wb[!state_pointer].mem_out = (uint32_t)(int16_t)(word & 0xFFFF);
            break;
        case 2:
            this->mem_wb[!state_pointer].mem_out = word;
            break;
        case 4:
            this->mem_wb[!state_pointer].mem_out = word & 0xFF;
            break;
        case 5:
            this->mem_wb[!state_pointer].mem_out = word & 0xFFFF;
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
    uint32_t rd = this->mem_wb[state_pointer].rd;

    if (rd == 0)
        return;

    switch (this->mem_wb[state_pointer].opcode)
    {
    case LOAD:
        this->x[rd] = this->mem_wb[state_pointer].mem_out;
        break;

    case LUI:
    case AUIPC:
    case JAL:
    case JALR:
    case OP_IMM:
    case OP:
        this->x[rd] = this->mem_wb[state_pointer].alu_out;
        break;

    default:
        break;
    }
}

void _pc_if::pass(Passable *next)
{
    IF_ID *if_id = static_cast<IF_ID *>(next);

    if_id->pc = this->pc;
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
    mem_wb->opcode  = this->opcode;
}

void _mem_wb::pass(Passable *)
{

}
