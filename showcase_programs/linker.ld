OUTPUT_ARCH(riscv)
ENTRY(_start)

MEMORY
{
    INSTR (rx) : ORIGIN = 0x00000000, LENGTH = 8192
    DATA  (rw) : ORIGIN = 0x00008000, LENGTH = 32768
}

SECTIONS
{
    .text : ALIGN(4)
    {
        KEEP(*(.text.start))
        *(.text .text.*)
        . = ALIGN(4);
        __text_end = .;
    } > INSTR

    .bss (NOLOAD) : ALIGN(4)
    {
        __bss_start = .;
        *(.bss .bss.* .sbss .sbss.*)
        *(COMMON)
        . = ALIGN(4);
        __bss_end = .;
    } > DATA

    /* Loads currently go to DDR, not instruction ROM. Refuse initializers or
       constant tables until a ROM-data/DDR initialization path is implemented. */
    .unsupported_data : ALIGN(4)
    {
        *(.data .data.* .sdata .sdata.*)
        *(.rodata .rodata.* .srodata .srodata.*)
        *(.got .got.* .init_array* .fini_array*)
    } > DATA

    __stack_top = ORIGIN(DATA) + LENGTH(DATA);
    __stack_limit = __stack_top - 4096;
    ASSERT(SIZEOF(.unsupported_data) == 0,
           "Initialized globals/constant tables are not supported by the current separate ROM/DDR boot flow")
    ASSERT(__bss_end <= __stack_limit, "Globals overlap the reserved 4 KiB stack")
    ASSERT(__text_end <= ORIGIN(INSTR) + LENGTH(INSTR), "Program exceeds the 8192-byte instruction ROM")
    /DISCARD/ : { *(.comment) *(.note*) *(.eh_frame*) }
}
