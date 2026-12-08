#pragma once
#include <stdint.h>
#include "memory.hpp"
#include <string>

#define GPR_CNT 32
#define OPCODE_MASK ~((~((uint32_t)0))<<7)
#define U_IMM_MASK (~((uint32_t)0))<<12
#define RD_MASK (~((uint32_t)0))<<20>>27<<7
#define NEXT_INSTRUCTION_OFFSET 4
#define TAKE 1
#define NO_TAKE 0

class RV32I;

const constexpr uint32_t code_cache_size = 10000;
const constexpr uint32_t data_cache_size = 10000;


typedef void (RV32I::*inst)(void);

class Passable{
    public:
    virtual void pass(Passable*) =0;
};

typedef struct _pc_if : public Passable
{
    uint32_t pc;

    _pc_if();
    virtual void pass(Passable*) override;
    std::string print();

} PC_IF;

typedef struct _if_id : public Passable
{
    uint32_t pc;
    uint32_t ir;

    _if_id();
    std::string print();
    virtual void pass(Passable*) override;

} IF_ID;

typedef struct _id_ex : public Passable
{
    uint32_t pc;
    uint32_t rs1;
    uint32_t rs2;
    uint32_t rd;
    uint32_t funct3;
    uint32_t funct7;
    int32_t imm;
    uint32_t opcode;

    _id_ex();
    virtual void pass(Passable*) override;
    std::string print();


} ID_EX;

typedef struct _ex_mem : public Passable
{
    uint32_t pc;
    uint32_t rs1;
    uint32_t rs2;
    uint32_t rd;
    uint32_t alu_out;
    uint32_t target_pc;
    uint32_t funct3;
    uint32_t funct7;
    int32_t imm;
    uint32_t opcode;

    _ex_mem();
    virtual void pass(Passable*) override;
    std::string print();

} EX_MEM;


typedef struct _mem_wb : public Passable
{
    uint32_t pc;
    uint32_t rd;
    uint32_t alu_out;
    uint32_t mem_out;
    uint32_t rs2;
    uint32_t rs1;
    uint32_t opcode;

    _mem_wb();
    virtual void pass(Passable*) override;
    std::string print();

} MEM_WB;


typedef struct _reg
{
    private:

    uint32_t x[GPR_CNT];

    public:

    _reg();
    uint32_t read(uint32_t i);
    void write(uint32_t i , uint32_t val);
    std::string print();
    
}REG_FILE;



class RV32I
{
    public:

    RV32I(uint8_t* code, uint8_t* data =nullptr);

    friend class RV32I_CTRL;

    void fetch();
    void decode();
    void execute();
    void mem();
    void wb();
    inline void change_state_pointer();
    void print_state();
    void print_data(uint32_t address);

    protected:

    inline void decode_r_type();
    inline void decode_i_type();
    inline void decode_s_type();
    inline void decode_b_type();
    inline void decode_u_type();
    inline void decode_j_type();
    inline void lui();
    inline void auipc();
    inline void jal();
    inline void jalr();
    inline void branch();
    inline void b(uint8_t (*cond)(uint32_t,uint32_t));
    inline void load();
    inline void store();
    inline void op_imm();
    inline void alu_imm(uint32_t (*op)(uint32_t,uint32_t));
    inline void op();
    inline void alu_reg(uint32_t (*op)(uint32_t,uint32_t));
    inline uint8_t get_opcode();
    
    private:

    REG_FILE gpr;
    PC_IF pc_if;
    IF_ID if_id[2];
    ID_EX id_ex[2];
    EX_MEM ex_mem[2];
    MEM_WB mem_wb [2];
    Memory<code_cache_size> code_cache;
    Memory<data_cache_size> data_cache;
    inst instruction;
    uint8_t take_branch;
    uint8_t take_prediction;
    uint8_t state_pointer;

};


inline void RV32I::decode_r_type()
{
    uint32_t inst = this->if_id[state_pointer].ir;

    this->id_ex[!state_pointer].rd     = (inst >> 7)  & 0x1F;
    this->id_ex[!state_pointer].funct3 = (inst >> 12) & 0x07;
    this->id_ex[!state_pointer].rs1    = (inst >> 15) & 0x1F;
    this->id_ex[!state_pointer].rs2    = (inst >> 20) & 0x1F;
    this->id_ex[!state_pointer].funct7 = (inst >> 25) & 0x7F;
}

inline void RV32I::decode_i_type()
{
    uint32_t inst = this->if_id[state_pointer].ir;

    this->id_ex[!state_pointer].rd     = (inst >> 7)  & 0x1F;
    this->id_ex[!state_pointer].funct3 = (inst >> 12) & 0x07;
    this->id_ex[!state_pointer].rs1    = (inst >> 15) & 0x1F;
    this->id_ex[!state_pointer].imm    = (uint32_t)((int32_t)inst >> 20);
}

inline void RV32I::decode_s_type()
{
    uint32_t inst = this->if_id[state_pointer].ir;

    this->id_ex[!state_pointer].funct3 = (inst >> 12) & 0x07;
    this->id_ex[!state_pointer].rs1    = (inst >> 15) & 0x1F;
    this->id_ex[!state_pointer].rs2    = (inst >> 20) & 0x1F;
    this->id_ex[!state_pointer].imm    = (uint32_t)((int32_t)(inst & 0xFE000000) >> 20)
                                       | ((inst >> 7) & 0x1F);
}

inline void RV32I::decode_b_type()
{
    uint32_t inst = this->if_id[state_pointer].ir;

    this->id_ex[!state_pointer].funct3 = (inst >> 12) & 0x07;
    this->id_ex[!state_pointer].rs1    = (inst >> 15) & 0x1F;
    this->id_ex[!state_pointer].rs2    = (inst >> 20) & 0x1F;
    this->id_ex[!state_pointer].imm    = (uint32_t)((int32_t)(inst & 0x80000000) >> 19)
                                       | ((inst << 4)  & 0x800)
                                       | ((inst >> 20) & 0x7E0)
                                       | ((inst >> 7)  & 0x1E);
}

inline void RV32I::decode_u_type()
{
    uint32_t inst = this->if_id[state_pointer].ir;

    this->id_ex[!state_pointer].rd  = (inst >> 7) & 0x1F;
    this->id_ex[!state_pointer].imm = inst & 0xFFFFF000;
}

inline void RV32I::decode_j_type()
{
    uint32_t inst = this->if_id[state_pointer].ir;

    this->id_ex[!state_pointer].rd  = (inst >> 7) & 0x1F;
    this->id_ex[!state_pointer].imm = (uint32_t)((int32_t)(inst & 0x80000000) >> 11)
                                    | (inst & 0xFF000)
                                    | ((inst >> 9)  & 0x800)
                                    | ((inst >> 20) & 0x7FE);
}

inline void RV32I::change_state_pointer()
{
    state_pointer ^= 1 ;
}



inline void RV32I::lui()
{
    this->ex_mem[!state_pointer].alu_out = this->id_ex[state_pointer].imm;
}

inline void RV32I::auipc()
{
    this->ex_mem[!state_pointer].alu_out = this->id_ex[state_pointer].pc + this->id_ex[state_pointer].imm;
}

inline void RV32I::jal()
{
    this->ex_mem[!state_pointer].alu_out = this->id_ex[state_pointer].pc + NEXT_INSTRUCTION_OFFSET;
    this->ex_mem[!state_pointer].target_pc  = this->id_ex[state_pointer].pc + this->id_ex[state_pointer].imm;
    take_branch = TAKE;
}

inline void RV32I::jalr()
{
    this->ex_mem[!state_pointer].alu_out = this->id_ex[state_pointer].pc + NEXT_INSTRUCTION_OFFSET;
    this->ex_mem[!state_pointer].target_pc  = (this->gpr.read(this->id_ex[state_pointer].rs1) + this->id_ex[state_pointer].imm) & ~1u;
    take_branch = TAKE;
}

inline void RV32I::branch()
{
    switch (id_ex[state_pointer].funct3)
    {
    case 0:
    {
        auto beq = [](uint32_t rs1,uint32_t rs2)-> uint8_t {return rs1 == rs2;};
        b(beq);
        break;
    }
    case 1:
    {
        auto bne = [](uint32_t rs1,uint32_t rs2)-> uint8_t {return rs1 != rs2;};
        b(bne);
        break;
    }
    case 4:
    {
        auto blt = [](uint32_t rs1,uint32_t rs2)-> uint8_t {return (int32_t)rs1 < (int32_t)rs2;};
        b(blt);
        break;
    }
    case 5:
    {
        auto bge = [](uint32_t rs1,uint32_t rs2)-> uint8_t {return (int32_t)rs1 >= (int32_t)rs2;};
        b(bge);
        break;
    }
    case 6:
    {
        auto bltu = [](uint32_t rs1,uint32_t rs2)-> uint8_t {return rs1 < rs2;};
        b(bltu);
        break;
    }
    case 7:
    {
        auto bgeu = [](uint32_t rs1,uint32_t rs2)-> uint8_t {return rs1 >= rs2;};
        b(bgeu);
        break;
    }
    default:
        break;
    }
}

inline void RV32I::b(uint8_t (*cond)(uint32_t ,uint32_t))
{
    if (cond(this->gpr.read(this->id_ex[state_pointer].rs1),this->gpr.read(this->id_ex[state_pointer].rs2)))
    {
        this->ex_mem[!state_pointer].target_pc = this->id_ex[state_pointer].pc + this->id_ex[state_pointer].imm;
        take_branch = TAKE;
        return ;
    }
    take_branch = NO_TAKE;
}

inline void RV32I::load()
{
    this->ex_mem[!state_pointer].alu_out = this->id_ex[state_pointer].imm + this->gpr.read(this->id_ex[state_pointer].rs1);
}

inline void RV32I::store()
{
    this->ex_mem[!state_pointer].alu_out = this->id_ex[state_pointer].imm + this->gpr.read(this->id_ex[state_pointer].rs1);
}

inline void RV32I::op_imm()
{
    switch (id_ex[state_pointer].funct3)
    {
    case 0:
    {
        auto addi = [](uint32_t rs1,uint32_t imm)-> uint32_t {return rs1 + imm;};
        alu_imm(addi);
        break;
    }
    case 1:
    {
        auto slli = [](uint32_t rs1,uint32_t imm)-> uint32_t {return rs1 << (imm & 0x1F);};
        alu_imm(slli);
        break;
    }
    case 2:
    {
        auto slti = [](uint32_t rs1,uint32_t imm)-> uint32_t {return (int32_t)rs1 < (int32_t)imm;};
        alu_imm(slti);
        break;
    }
    case 3:
    {
        auto sltiu = [](uint32_t rs1,uint32_t imm)-> uint32_t {return rs1 < imm;};
        alu_imm(sltiu);
        break;
    }
    case 4:
    {
        auto xori = [](uint32_t rs1,uint32_t imm)-> uint32_t {return rs1 ^ imm;};
        alu_imm(xori);
        break;
    }
    case 5:
    {
        auto srli = [](uint32_t rs1,uint32_t imm)-> uint32_t {return rs1 >> (imm & 0x1F);};
        auto srai = [](uint32_t rs1,uint32_t imm)-> uint32_t {return (uint32_t)((int32_t)rs1 >> (imm & 0x1F));};
        if (this->id_ex[state_pointer].imm & 0x400)
            alu_imm(srai);
        else
            alu_imm(srli);
        break;
    }
    case 6:
    {
        auto ori = [](uint32_t rs1,uint32_t imm)-> uint32_t {return rs1 | imm;};
        alu_imm(ori);
        break;
    }
    case 7:
    {
        auto andi = [](uint32_t rs1,uint32_t imm)-> uint32_t {return rs1 & imm;};
        alu_imm(andi);
        break;
    }
    default:
        break;
    }
}

inline void RV32I::alu_imm(uint32_t (*op)(uint32_t,uint32_t))
{
    this->ex_mem[!state_pointer].alu_out = op(this->gpr.read(this->id_ex[state_pointer].rs1),this->id_ex[state_pointer].imm);
}

inline void RV32I::op()
{
    switch (id_ex[state_pointer].funct3)
    {
    case 0:
    {
        auto add = [](uint32_t rs1,uint32_t rs2)-> uint32_t {return rs1 + rs2;};
        auto sub = [](uint32_t rs1,uint32_t rs2)-> uint32_t {return rs1 - rs2;};
        if (this->id_ex[state_pointer].funct7 & 0x20)
            alu_reg(sub);
        else
            alu_reg(add);
        break;
    }
    case 1:
    {
        auto sll = [](uint32_t rs1,uint32_t rs2)-> uint32_t {return rs1 << (rs2 & 0x1F);};
        alu_reg(sll);
        break;
    }
    case 2:
    {
        auto slt = [](uint32_t rs1,uint32_t rs2)-> uint32_t {return (int32_t)rs1 < (int32_t)rs2;};
        alu_reg(slt);
        break;
    }
    case 3:
    {
        auto sltu = [](uint32_t rs1,uint32_t rs2)-> uint32_t {return rs1 < rs2;};
        alu_reg(sltu);
        break;
    }
    case 4:
    {
        auto xor_ = [](uint32_t rs1,uint32_t rs2)-> uint32_t {return rs1 ^ rs2;};
        alu_reg(xor_);
        break;
    }
    case 5:
    {
        auto srl = [](uint32_t rs1,uint32_t rs2)-> uint32_t {return rs1 >> (rs2 & 0x1F);};
        auto sra = [](uint32_t rs1,uint32_t rs2)-> uint32_t {return (uint32_t)((int32_t)rs1 >> (rs2 & 0x1F));};
        if (this->id_ex[state_pointer].funct7 & 0x20)
            alu_reg(sra);
        else
            alu_reg(srl);
        break;
    }
    case 6:
    {
        auto or_ = [](uint32_t rs1,uint32_t rs2)-> uint32_t {return rs1 | rs2;};
        alu_reg(or_);
        break;
    }
    case 7:
    {
        auto and_ = [](uint32_t rs1,uint32_t rs2)-> uint32_t {return rs1 & rs2;};
        alu_reg(and_);
        break;
    }
    default:
        break;
    }
}

inline void RV32I::alu_reg(uint32_t (*op)(uint32_t,uint32_t))
{
    this->ex_mem[!state_pointer].alu_out = op(this->gpr.read(this->id_ex[state_pointer].rs1),this->gpr.read(this->id_ex[state_pointer].rs2));
}

inline uint8_t RV32I::get_opcode()
{
    return this->if_id[state_pointer].ir & OPCODE_MASK;
}



