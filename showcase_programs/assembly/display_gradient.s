	.file	"display_gradient.c"
	.option nopic
	.option norelax
	.attribute arch, "rv32i2p1_m2p0"
	.attribute unaligned_access, 0
	.attribute stack_align, 16
# GNU C11 (GCC) version 13.4.0 (riscv32-xilinx-elf)
#	compiled by GNU C version 13.4.0, GMP version 6.3.0, MPFR version 4.2.1, MPC version 1.3.1, isl version none
# GGC heuristics: --param ggc-min-expand=100 --param ggc-min-heapsize=131072
# options passed: -mabi=ilp32 -mno-relax -mno-small-data-limit=0 -mstrict-align -misa-spec=20191213 -march=rv32im -Os -std=c11 -ffreestanding -fno-builtin -fno-pie -fno-stack-protector -fno-common -fno-unwind-tables -fno-asynchronous-unwind-tables -fno-jump-tables -fno-tree-loop-distribute-patterns
	.text
	.section	.text.startup,"ax",@progbits
	.align	2
	.globl	main
	.type	main, @function
main:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\display_gradient.c:57:                 rgb = WHITE;
	li	a3,16777216		# tmp150,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\display_gradient.c:42:     for (uint32_t y = 0; y < GRID_HEIGHT; ++y) {
	li	a4,0		# y,
	li	a7,1280		# tmp159,
	li	a0,16384		# tmp161,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\display_gradient.c:57:                 rgb = WHITE;
	addi	a3,a3,-1	#, rgb, tmp150
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\display_gradient.c:43:         for (uint32_t x = 0; x < GRID_WIDTH; ++x) {
	li	t1,64		# tmp157,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\display_gradient.c:56:             if (x == 0 || y == 0 || x == GRID_WIDTH - 1 || y == GRID_HEIGHT - 1)
	li	t4,63		# tmp169,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\display_gradient.c:56:             if (x == 0 || y == 0 || x == GRID_WIDTH - 1 || y == GRID_HEIGHT - 1)
	li	t5,47		# tmp170,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\display_gradient.c:42:     for (uint32_t y = 0; y < GRID_HEIGHT; ++y) {
	li	t3,48		# tmp158,
.L2:
	slli	a1,a4,8	#, tmp160, y
	mul	a6,a4,a7	# _14, y, tmp159
	add	a1,a1,a0	# tmp161, ivtmp.10, tmp160
	li	a2,0		# x,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\display_gradient.c:57:                 rgb = WHITE;
	mv	a5,a3	# rgb, rgb
	j	.L6		#
.L4:
	mv	a5,a3	# rgb, rgb
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\display_gradient.c:56:             if (x == 0 || y == 0 || x == GRID_WIDTH - 1 || y == GRID_HEIGHT - 1)
	beq	a4,zero,.L6	#, y,,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\display_gradient.c:56:             if (x == 0 || y == 0 || x == GRID_WIDTH - 1 || y == GRID_HEIGHT - 1)
	beq	a2,t4,.L6	#, x, tmp169,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\display_gradient.c:56:             if (x == 0 || y == 0 || x == GRID_WIDTH - 1 || y == GRID_HEIGHT - 1)
	beq	a4,t5,.L6	#, y, tmp170,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\display_gradient.c:52:             uint32_t blue = (x ^ y) << 2;
	xor	a5,a2,a4	# y, tmp153, x
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\display_gradient.c:52:             uint32_t blue = (x ^ y) << 2;
	slli	a5,a5,2	#, blue, tmp153
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\display_gradient.c:53:             uint32_t rgb = (red << 16) | (green << 8) | blue;
	slli	t6,a2,18	#, tmp155, x
	or	a5,a5,t6	# tmp155, tmp156, blue
	or	a5,a5,a6	# _14, rgb, tmp156
.L6:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\display_gradient.c:76:             framebuffer[y * GRID_WIDTH + x] = rgb;
	sw	a5,0(a1)	# rgb, *_8
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\display_gradient.c:43:         for (uint32_t x = 0; x < GRID_WIDTH; ++x) {
	addi	a2,a2,1	#, x, x
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\display_gradient.c:43:         for (uint32_t x = 0; x < GRID_WIDTH; ++x) {
	addi	a1,a1,4	#, ivtmp.10, ivtmp.10
	bne	a2,t1,.L4	#, x, tmp157,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\display_gradient.c:42:     for (uint32_t y = 0; y < GRID_HEIGHT; ++y) {
	addi	a4,a4,1	#, y, y
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\display_gradient.c:42:     for (uint32_t y = 0; y < GRID_HEIGHT; ++y) {
	bne	a4,t3,.L2	#, y, tmp158,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\display_gradient.c:86:     while (framebuffer[GRID_WIDTH * GRID_HEIGHT - 1] != WHITE) {
	li	a4,28672		# tmp162,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\display_gradient.c:86:     while (framebuffer[GRID_WIDTH * GRID_HEIGHT - 1] != WHITE) {
	li	a5,16777216		# tmp165,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\display_gradient.c:86:     while (framebuffer[GRID_WIDTH * GRID_HEIGHT - 1] != WHITE) {
	addi	a4,a4,-4	#, tmp162, tmp162
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\display_gradient.c:86:     while (framebuffer[GRID_WIDTH * GRID_HEIGHT - 1] != WHITE) {
	addi	a5,a5,-1	#, tmp164, tmp165
.L5:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\display_gradient.c:86:     while (framebuffer[GRID_WIDTH * GRID_HEIGHT - 1] != WHITE) {
	lw	a3,0(a4)		# _9, MEM[(volatile uint32_t *)28668B]
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\display_gradient.c:86:     while (framebuffer[GRID_WIDTH * GRID_HEIGHT - 1] != WHITE) {
	bne	a3,a5,.L5	#, _9, tmp164,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\display_gradient.c:94: }
	li	a0,0		#,
	ret	
	.size	main, .-main
	.ident	"GCC: (GNU) 13.4.0"
