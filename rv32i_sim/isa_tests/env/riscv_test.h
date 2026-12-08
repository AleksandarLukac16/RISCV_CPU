#ifndef RV32I_SIM_TEST_H
#define RV32I_SIM_TEST_H

#define RVTEST_RV32U
#define RVTEST_RV64U

#define TESTNUM gp

#define RVTEST_CODE_BEGIN \
        .text;            \
        .globl _start;    \
_start:

#define RVTEST_CODE_END

#define RVTEST_PASS       \
        li TESTNUM, 1;    \
        ecall

#define RVTEST_FAIL              \
        sll TESTNUM, TESTNUM, 1; \
        or TESTNUM, TESTNUM, 1;  \
        ecall

#define RVTEST_DATA_BEGIN
#define RVTEST_DATA_END

#endif
