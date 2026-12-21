#include "rv32i.hpp"
#include "opcodes.hpp"
#include <iostream>
#include <cstdio>

static std::string to_hex(uint32_t val)
{
    char buf[11];
    snprintf(buf, sizeof(buf), "0x%08X", val);
    return std::string(buf);
}

RV32I::RV32I(uint8_t *code, uint8_t *data):code_cache(code),data_cache(data),
take_branch(NO_TAKE),take_prediction(0),state_pointer(0)
{

}



void RV32I::fetch()
{
    if(take_branch == TAKE)
    {
        this->pc_if.pc = this->ex_mem[state_pointer].target_pc;
        take_branch = NO_TAKE;
    }

    uint32_t pc = this->pc_if.pc;

    this->if_id[!state_pointer].ir = this->code_cache.read(pc);

    this->pc_if.pass(&this->if_id[!state_pointer]);

    this->pc_if.pc = pc + NEXT_INSTRUCTION_OFFSET;
}

void RV32I::decode()
{
    switch (get_opcode())
    {
    case  LUI:
        
        decode_u_type();
        instruction = &RV32I::lui;
        break;

    case  AUIPC:
        decode_u_type();
        instruction = &RV32I::auipc;
        break;

    case  JAL:
        decode_j_type();
        instruction = &RV32I::jal;
        break;

    case  JALR:
        decode_i_type();
        instruction = &RV32I::jalr;
        break;

    case  BRANCH:
        decode_b_type();
        instruction = &RV32I::branch;
        break;

    case  LOAD:
        decode_i_type();
        instruction = &RV32I::load;
        break;

    case  STORE:
        decode_s_type();
        instruction = &RV32I::store;
        break;

    case  OP_IMM:
        decode_i_type();
        instruction = &RV32I::op_imm;

        break;

    case  OP:
        decode_r_type();
        instruction = &RV32I::op;
        break;

    case  FENCE:
        
        std::cout<<"ERROR"<<std::endl;
        while(1){};
        break;

    case  SYSTEM:
        
        if(this->gpr.read(3) == 1)
        {
            std::cout<<"TEST PASS"<<std::endl;
            std::cout<<"PC at :"<<to_hex(this->if_id[this->state_pointer].pc)<<std::endl;
            print_state();
        }else 
        {
            std::cout<<"TEST FAIL"<<this->gpr.read(3)<<std::endl<<std::endl;
        }
        exit(0);
        break;

    default:
        break;
    }
    this->if_id[state_pointer].pass(&this->id_ex[!state_pointer]);
}

void RV32I::execute()
{
    //terms given by control unit
    (this->*instruction)();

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
        uint32_t data = this->gpr.read(this->ex_mem[state_pointer].rs2);

        switch (this->ex_mem[state_pointer].funct3)
        {
        case 0:
            this->data_cache.write(address, (uint8_t)data);
            break;
        case 1:
            this->data_cache.write(address, (uint8_t)data);
            this->data_cache.write(address + 1, (uint8_t)(data >> 8));
            break;
        case 2:
            this->data_cache.write(address, (uint8_t)data);
            this->data_cache.write(address + 1, (uint8_t)(data >> 8));
            this->data_cache.write(address + 2, (uint8_t)(data >> 16));
            this->data_cache.write(address + 3, (uint8_t)(data >> 24));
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

    switch (this->mem_wb[state_pointer].opcode)
    {
    case LOAD:
        this->gpr.write(rd, this->mem_wb[state_pointer].mem_out);
        break;

    case LUI:
    case AUIPC:
    case JAL:
    case JALR:
    case OP_IMM:
    case OP:
        this->gpr.write(rd, this->mem_wb[state_pointer].alu_out);
        break;

    default:
        break;
    }
}

_pc_if::_pc_if():pc(0){}

void _pc_if::pass(Passable *next)
{
    IF_ID *if_id = static_cast<IF_ID *>(next);

    if_id->pc = this->pc;
}

std::string _pc_if::print()
{
    return std::string("PC_IF: \n").append("PC: ").append(to_hex(this->pc));
}

_if_id::_if_id():pc(0),ir(0){}

std::string _if_id::print()
{
    std::string pc_s= to_hex(this->pc);
    std::string ir_s = to_hex(this->ir);

    return std::string("IF_ID :\n").append("PC:").append(pc_s)
    .append("\n").append("IR:").append(ir_s);
}

void _if_id::pass(Passable *next)
{
    ID_EX *id_ex = static_cast<ID_EX *>(next);

    id_ex->pc     = this->pc;
    id_ex->opcode = this->ir & OPCODE_MASK;
}

_id_ex::_id_ex():pc(0),rs1(0),rs2(0),rd(0),funct3(0),funct7(0),imm(0),opcode(0){}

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

std::string _id_ex::print()
{
    return std::string("ID_EX :\n")
    .append("PC:").append(to_hex(this->pc)).append("\n")
    .append("RS1:").append(std::to_string(this->rs1)).append("\n")
    .append("RS2:").append(std::to_string(this->rs2)).append("\n")
    .append("RD:").append(std::to_string(this->rd)).append("\n")
    .append("FUNCT3:").append(std::to_string(this->funct3)).append("\n")
    .append("FUNCT7:").append(std::to_string(this->funct7)).append("\n")
    .append("IMM:").append(std::to_string(this->imm)).append("\n")
    .append("OPCODE:").append(std::to_string(this->opcode));
}

_ex_mem::_ex_mem():pc(0),rs1(0),rs2(0),rd(0),alu_out(0),target_pc(0),funct3(0),funct7(0),imm(0),opcode(0){}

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

std::string _ex_mem::print()
{
    return std::string("EX_MEM :\n")
    .append("PC:").append(to_hex(this->pc)).append("\n")
    .append("RS1:").append(std::to_string(this->rs1)).append("\n")
    .append("RS2:").append(std::to_string(this->rs2)).append("\n")
    .append("RD:").append(std::to_string(this->rd)).append("\n")
    .append("ALU_OUT:").append(std::to_string(this->alu_out)).append("\n")
    .append("TARGET_PC:").append(to_hex(this->target_pc)).append("\n")
    .append("FUNCT3:").append(std::to_string(this->funct3)).append("\n")
    .append("FUNCT7:").append(std::to_string(this->funct7)).append("\n")
    .append("IMM:").append(std::to_string(this->imm)).append("\n")
    .append("OPCODE:").append(std::to_string(this->opcode));
}

_mem_wb::_mem_wb():pc(0),rd(0),alu_out(0),mem_out(0),rs2(0),rs1(0),opcode(0){}

void _mem_wb::pass(Passable *)
{

}

std::string _mem_wb::print()
{
    return std::string("MEM_WB :\n")
    .append("PC:").append(to_hex(this->pc)).append("\n")
    .append("RD:").append(std::to_string(this->rd)).append("\n")
    .append("ALU_OUT:").append(std::to_string(this->alu_out)).append("\n")
    .append("MEM_OUT:").append(std::to_string(this->mem_out)).append("\n")
    .append("RS2:").append(std::to_string(this->rs2)).append("\n")
    .append("RS1:").append(std::to_string(this->rs1)).append("\n")
    .append("OPCODE:").append(std::to_string(this->opcode));
}

_reg::_reg():x{}{}

uint32_t _reg::read(uint32_t i)
{
    if(i == 0) return 0;
    return x[i];
}

void _reg::write(uint32_t i,uint32_t val)
{
    if (i == 0) return;
    x[i] = val;


}

std::string _reg::print()
{
    std::string s("REG_FILE :");

    for (uint32_t i = 0; i < GPR_CNT; i++)
        s.append("\nx").append(std::to_string(i)).append(":").append(to_hex(this->read(i)));

    return s;
}


void RV32I::print_data(uint32_t address)
{
    std::cout<<"DATA["<<to_hex(address)<<"]: "<<to_hex(this->data_cache.read(address))<<std::endl;
}

void RV32I::print_state()
{
    std::cout<<"PC_IF :\n"
    <<"_______________________\n"
    <<"State t: "<<this->pc_if.print()<<"\n"
    <<"State t+1: "<<this->pc_if.print()<<"\n\n";

    std::cout<<"IF_ID :\n"
    <<"_______________________\n"
    <<"State t: "<<this->if_id[state_pointer].print()<<"\n"
    <<"State t+1: "<<this->if_id[!state_pointer].print()<<"\n\n";

    std::cout<<"ID_EX :\n"
    <<"_______________________\n"
    <<"State t: "<<this->id_ex[state_pointer].print()<<"\n"
    <<"State t+1: "<<this->id_ex[!state_pointer].print()<<"\n\n";

    std::cout<<"EX_MEM :\n"
    <<"_______________________\n"
    <<"State t: "<<this->ex_mem[state_pointer].print()<<"\n"
    <<"State t+1: "<<this->ex_mem[!state_pointer].print()<<"\n\n";

    std::cout<<"MEM_WB :\n"
    <<"_______________________\n"
    <<"State t: "<<this->mem_wb[state_pointer].print()<<"\n"
    <<"State t+1: "<<this->mem_wb[!state_pointer].print()<<"\n\n";

    std::cout<<"REG_FILE :\n"
    <<"_______________________\n"
    <<this->gpr.print()<<"\n\n";
}
