    .section .text.start,"ax",@progbits
    .globl _start
    .type _start,@function
    .option norvc
    .option norelax
_start:
    # RV32 ILP32 stack: 16-byte aligned, grows down through DDR3 RAM.
    la sp, __stack_top

    # Zero uninitialized globals before entering C. No ROM-data copy is used.
    la t0, __bss_start
    la t1, __bss_end
1:
    bgeu t0, t1, 2f
    sw zero, 0(t0)
    addi t0, t0, 4
    j 1b
2:
    call main
    .globl _halt
_halt:
    j _halt
    .size _start, .-_start
