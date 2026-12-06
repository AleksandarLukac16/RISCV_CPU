MEMORY
{
    CODE (rx) : ORIGIN = 0x0 , LENGTH = 4K
    DATA (rw) : ORIGIN = 0x1000 , LENGTH = 4K
}
SECTIONS
{
    .text :
    {
        *(.text*)
        *(.rodata*)
    } >CODE
    .data :
    {
        *(.data*)
    }>DATA
}