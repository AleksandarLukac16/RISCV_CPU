

.section .data
some_data:
.word 0x11223344

.section .text
_start:
la x1 , some_data
sw x0 , 0(x1)
lw x2, 0(x1)
ecall

.end