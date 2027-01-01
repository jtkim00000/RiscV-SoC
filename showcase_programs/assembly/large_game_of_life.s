	.file	"large_game_of_life.c"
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
	.align	2
	.type	cell_alive, @function
cell_alive:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:69:     if (x < 0 || x >= (int)GRID_WIDTH ||
	li	a5,159		# tmp145,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:68: {
	mv	a4,a0	# generation, tmp163
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:69:     if (x < 0 || x >= (int)GRID_WIDTH ||
	bgtu	a1,a5,.L3	#, x, tmp145,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:69:     if (x < 0 || x >= (int)GRID_WIDTH ||
	li	a5,-1		# tmp146,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:71:         return 0u;
	li	a0,0		# <retval>,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:69:     if (x < 0 || x >= (int)GRID_WIDTH ||
	beq	a2,a5,.L1	#, y, tmp146,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:70:         y < 0 || y >= (int)GRID_HEIGHT) {
	li	a5,120		# tmp147,
	beq	a2,a5,.L1	#, y, tmp147,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:75:     uint32_t word = grids[generation][(uint32_t)y][column >> 5];
	li	a0,5		# tmp151,
	mul	a2,a2,a0	# tmp152, y, tmp151
	li	a0,600		# tmp153,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:75:     uint32_t word = grids[generation][(uint32_t)y][column >> 5];
	srli	a3,a1,5	#, tmp150, x
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:75:     uint32_t word = grids[generation][(uint32_t)y][column >> 5];
	lui	a5,%hi(grids)	# tmp148,
	addi	a5,a5,%lo(grids)	# tmp149, tmp148,
	mul	a4,a4,a0	# tmp154, generation, tmp153
	add	a2,a2,a4	# tmp154, tmp155, tmp152
	add	a2,a2,a3	# tmp150, tmp156, tmp155
	slli	a2,a2,2	#, tmp157, tmp156
	add	a5,a5,a2	# tmp157, tmp158, tmp149
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:77:     return (word >> (column & 31u)) & 1u;
	lw	a0,0(a5)		# grids[generation_10(D)][y.3_2][_3], grids[generation_10(D)][y.3_2][_3]
	srl	a0,a0,a1	# x, tmp160, grids[generation_10(D)][y.3_2][_3]
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:77:     return (word >> (column & 31u)) & 1u;
	andi	a0,a0,1	#, <retval>, tmp160
	ret	
.L3:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:71:         return 0u;
	li	a0,0		# <retval>,
.L1:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:78: }
	ret	
	.size	cell_alive, .-cell_alive
	.section	.text.startup,"ax",@progbits
	.align	2
	.globl	main
	.type	main, @function
main:
	addi	sp,sp,-112	#,,
	sw	s8,72(sp)	#,
	li	a1,4096		# tmp199,
	lui	s8,%hi(grids)	# tmp198,
	addi	a3,s8,%lo(grids)	# ivtmp.55, tmp198,
	addi	a1,a1,-1696	#, tmp199, tmp199
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:89:     uint32_t random_state = 0x6D2B79F5u;
	li	a5,1831567360		# random_state,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:81: {
	sw	ra,108(sp)	#,
	sw	s0,104(sp)	#,
	sw	s1,100(sp)	#,
	sw	s2,96(sp)	#,
	sw	s3,92(sp)	#,
	sw	s4,88(sp)	#,
	sw	s5,84(sp)	#,
	sw	s6,80(sp)	#,
	sw	s7,76(sp)	#,
	sw	s9,68(sp)	#,
	sw	s10,64(sp)	#,
	sw	s11,60(sp)	#,
	add	t1,a3,a1	# tmp199, _118, ivtmp.55
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:89:     uint32_t random_state = 0x6D2B79F5u;
	addi	a5,a5,-1547	#, random_state, random_state
	addi	s8,s8,%lo(grids)	# tmp239, tmp198,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:105:                 if ((noise & 255u) < 90u)
	li	t3,89		# tmp203,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:106:                     packed |= 1u << bit;
	li	t6,1		# tmp299,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:102:             for (uint32_t bit = 0; bit < 32u; ++bit) {
	li	t4,32		# tmp206,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:99:         for (uint32_t word = 0; word < WORDS_PER_ROW; ++word) {
	li	t5,5		# tmp210,
.L7:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:100:             uint32_t packed = 0u;
	mv	a2,a3	# ivtmp.46, ivtmp.55
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:99:         for (uint32_t word = 0; word < WORDS_PER_ROW; ++word) {
	li	a6,0		# word,
	j	.L12		#
.L9:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:55:     value ^= value << 13;
	slli	a4,a5,13	#, tmp201, random_state
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:55:     value ^= value << 13;
	xor	a4,a4,a5	# random_state, value, tmp201
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:56:     value ^= value >> 17;
	srli	a5,a4,17	#, _73, value
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:56:     value ^= value >> 17;
	xor	a4,a4,a5	# _73, value, value
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:57:     value ^= value << 5;
	slli	a5,a4,5	#, _75, value
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:57:     value ^= value << 5;
	xor	a5,a4,a5	# _75, random_state, value
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:105:                 if ((noise & 255u) < 90u)
	andi	a4,a5,255	#, tmp202, random_state
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:105:                 if ((noise & 255u) < 90u)
	bgtu	a4,t3,.L8	#, tmp202, tmp203,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:106:                     packed |= 1u << bit;
	sll	a4,t6,a0	# bit, tmp204, tmp299
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:106:                     packed |= 1u << bit;
	or	a7,a7,a4	# tmp204, packed, packed
.L8:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:102:             for (uint32_t bit = 0; bit < 32u; ++bit) {
	addi	a0,a0,1	#, bit, bit
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:102:             for (uint32_t bit = 0; bit < 32u; ++bit) {
	bne	a0,t4,.L9	#, bit, tmp206,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:109:             grids[0][y][word] = packed;
	sw	a7,0(a2)	# packed, MEM[(long unsigned int *)_125]
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:110:             grids[1][y][word] = 0u;
	add	a4,a2,a1	# tmp199, tmp207, ivtmp.46
	sw	zero,0(a4)	#, MEM[(long unsigned int *)_123]
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:99:         for (uint32_t word = 0; word < WORDS_PER_ROW; ++word) {
	addi	a6,a6,1	#, word, word
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:99:         for (uint32_t word = 0; word < WORDS_PER_ROW; ++word) {
	addi	a2,a2,4	#, ivtmp.46, ivtmp.46
	beq	a6,t5,.L10	#, word, tmp210,
.L12:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:102:             for (uint32_t bit = 0; bit < 32u; ++bit) {
	li	a0,0		# bit,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:100:             uint32_t packed = 0u;
	li	a7,0		# packed,
	j	.L9		#
.L10:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:98:     for (uint32_t y = 0; y < GRID_HEIGHT; ++y) {
	addi	a3,a3,20	#, ivtmp.55, ivtmp.55
	bne	t1,a3,.L7	#, _118, ivtmp.55,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:152:                            : 0x00080B10u;
	li	s9,528384		# iftmp.0_41,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:34:         return 0x00100618u;  /* Almost black-purple. */
	li	a5,1048576		# iftmp.0_41,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:36:         return 0x00440154u;  /* Purple. */
	li	a4,4456448		# iftmp.0_41,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:38:         return 0x003B528Bu;  /* Blue. */
	li	a3,3887104		# iftmp.0_41,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:40:         return 0x0021918Cu;  /* Teal. */
	li	a6,2199552		# iftmp.0_41,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:42:         return 0x005EC962u;  /* Green. */
	li	a7,6213632		# iftmp.0_41,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:44:     return 0x00FDE725u;      /* Yellow: five or more. */
	li	t1,16637952		# iftmp.0_41,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:90:     uint32_t current = 0u;
	li	s7,0		# next,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:152:                            : 0x00080B10u;
	addi	s9,s9,-1264	#, iftmp.0_41, iftmp.0_41
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:34:         return 0x00100618u;  /* Almost black-purple. */
	addi	a5,a5,1560	#, iftmp.0_41, iftmp.0_41
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:36:         return 0x00440154u;  /* Purple. */
	addi	a4,a4,340	#, iftmp.0_41, iftmp.0_41
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:38:         return 0x003B528Bu;  /* Blue. */
	addi	a3,a3,651	#, iftmp.0_41, iftmp.0_41
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:40:         return 0x0021918Cu;  /* Teal. */
	addi	a6,a6,396	#, iftmp.0_41, iftmp.0_41
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:42:         return 0x005EC962u;  /* Green. */
	addi	a7,a7,-1694	#, iftmp.0_41, iftmp.0_41
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:44:     return 0x00FDE725u;      /* Yellow: five or more. */
	addi	t1,t1,1829	#, iftmp.0_41, iftmp.0_41
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:172:                     grids[next][y][x >> 5] = next_word;
	li	t2,600		# tmp269,
.L11:
	sw	s7,4(sp)	# next, %sfp
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:115:         uint32_t next = current ^ 1u;
	xori	s7,s7,1	#, next, next
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:172:                     grids[next][y][x >> 5] = next_word;
	mul	a2,s7,t2	# tmp270, next, tmp269
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:123:         for (uint32_t y = 0; y < GRID_HEIGHT; ++y) {
	li	s2,0		# y,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:172:                     grids[next][y][x >> 5] = next_word;
	sw	a2,16(sp)	# tmp270, %sfp
.L13:
	li	a2,640		# tmp314,
	mul	s4,s2,a2	# tmp236, y, tmp314
	li	a2,1048576		# tmp315,
	lw	a1,16(sp)		# tmp270, %sfp
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:126:             for (uint32_t x = 0; x < GRID_WIDTH; ++x) {
	li	s0,0		# x,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:124:             uint32_t next_word = 0u;
	li	s6,0		# next_word,
	addi	s3,s2,1	#, _131, y
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:126:             for (uint32_t x = 0; x < GRID_WIDTH; ++x) {
	li	s11,160		# tmp233,
	add	s4,s4,a2	# tmp315, ivtmp.24, tmp236
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:131:                     cell_alive(current, column - 1, row - 1) +
	addi	a2,s2,-1	#, _4, y
	sw	a2,8(sp)	# _4, %sfp
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:172:                     grids[next][y][x >> 5] = next_word;
	li	a2,5		# tmp317,
	mul	a2,s2,a2	# tmp268, y, tmp317
	add	a2,a2,a1	# tmp270, tmp271, tmp268
	sw	a2,20(sp)	# tmp271, %sfp
.L18:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:131:                     cell_alive(current, column - 1, row - 1) +
	lw	a2,8(sp)		#, %sfp
	lw	a0,4(sp)		#, %sfp
	addi	s10,s0,-1	#, _3, x
	mv	a1,s10	#, _3
	sw	t1,44(sp)	# iftmp.0_41, %sfp
	sw	a7,40(sp)	# iftmp.0_41, %sfp
	sw	a6,36(sp)	# iftmp.0_41, %sfp
	sw	a3,32(sp)	# iftmp.0_41, %sfp
	sw	a4,28(sp)	# iftmp.0_41, %sfp
	sw	a5,24(sp)	# iftmp.0_41, %sfp
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:127:                 int column = (int)x;
	sw	s0,12(sp)	# x, %sfp
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:131:                     cell_alive(current, column - 1, row - 1) +
	call	cell_alive		#
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:132:                     cell_alive(current, column,     row - 1) +
	lw	a2,8(sp)		#, %sfp
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:131:                     cell_alive(current, column - 1, row - 1) +
	mv	s5,a0	# _5, tmp302
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:132:                     cell_alive(current, column,     row - 1) +
	lw	a0,4(sp)		#, %sfp
	mv	a1,s0	#, x
	mv	s1,s0	# x, x
	call	cell_alive		#
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:133:                     cell_alive(current, column + 1, row - 1) +
	lw	a2,8(sp)		#, %sfp
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:131:                     cell_alive(current, column - 1, row - 1) +
	add	s5,s5,a0	# tmp303, _7, _5
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:133:                     cell_alive(current, column + 1, row - 1) +
	lw	a0,4(sp)		#, %sfp
	addi	s0,s0,1	#, x, x
	mv	a1,s0	#, x
	call	cell_alive		#
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:132:                     cell_alive(current, column,     row - 1) +
	add	s5,s5,a0	# tmp304, _10, _7
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:134:                     cell_alive(current, column - 1, row)     +
	lw	a0,4(sp)		#, %sfp
	mv	a1,s10	#, _3
	mv	a2,s2	#, y
	call	cell_alive		#
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:133:                     cell_alive(current, column + 1, row - 1) +
	add	s5,s5,a0	# tmp305, _12, _10
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:135:                     cell_alive(current, column + 1, row)     +
	lw	a0,4(sp)		#, %sfp
	mv	a2,s2	#, y
	mv	a1,s0	#, x
	call	cell_alive		#
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:134:                     cell_alive(current, column - 1, row)     +
	add	s5,s5,a0	# tmp306, _14, _12
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:136:                     cell_alive(current, column - 1, row + 1) +
	lw	a0,4(sp)		#, %sfp
	mv	a1,s10	#, _3
	mv	a2,s3	#, _131
	call	cell_alive		#
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:135:                     cell_alive(current, column + 1, row)     +
	add	s5,s5,a0	# tmp307, _18, _14
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:137:                     cell_alive(current, column,     row + 1) +
	lw	a0,4(sp)		#, %sfp
	mv	a2,s3	#, _131
	mv	a1,s1	#, x
	call	cell_alive		#
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:136:                     cell_alive(current, column - 1, row + 1) +
	add	s10,s5,a0	# tmp308, _20, _18
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:138:                     cell_alive(current, column + 1, row + 1);
	lw	a0,4(sp)		#, %sfp
	mv	a2,s3	#, _131
	mv	a1,s0	#, x
	call	cell_alive		#
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:130:                 uint32_t neighbors =
	add	s10,s10,a0	# tmp309, neighbors, _20
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:141:                     cell_alive(current, column, row);
	lw	a0,4(sp)		#, %sfp
	mv	a2,s2	#, y
	mv	a1,s1	#, x
	call	cell_alive		#
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:152:                            : 0x00080B10u;
	lw	a5,24(sp)		# iftmp.0_41, %sfp
	lw	a4,28(sp)		# iftmp.0_41, %sfp
	lw	a3,32(sp)		# iftmp.0_41, %sfp
	lw	a6,36(sp)		# iftmp.0_41, %sfp
	lw	a7,40(sp)		# iftmp.0_41, %sfp
	lw	t1,44(sp)		# iftmp.0_41, %sfp
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:152:                            : 0x00080B10u;
	mv	a2,s9	# iftmp.0_41, iftmp.0_41
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:152:                            : 0x00080B10u;
	li	t6,31		# tmp221,
	li	t3,1		# tmp258,
	li	t4,2		# tmp260,
	li	t5,3		# tmp262,
	li	t0,4		# tmp264,
	li	t2,600		# tmp269,
	beq	a0,zero,.L14	#, living,,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:34:         return 0x00100618u;  /* Almost black-purple. */
	mv	a2,a5	# iftmp.0_41, iftmp.0_41
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:33:     if (neighbors == 0u)
	beq	s10,zero,.L14	#, neighbors,,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:36:         return 0x00440154u;  /* Purple. */
	mv	a2,a4	# iftmp.0_41, iftmp.0_41
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:35:     if (neighbors == 1u)
	beq	s10,t3,.L14	#, neighbors, tmp258,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:38:         return 0x003B528Bu;  /* Blue. */
	mv	a2,a3	# iftmp.0_41, iftmp.0_41
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:37:     if (neighbors == 2u)
	beq	s10,t4,.L14	#, neighbors, tmp260,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:40:         return 0x0021918Cu;  /* Teal. */
	mv	a2,a6	# iftmp.0_41, iftmp.0_41
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:39:     if (neighbors == 3u)
	beq	s10,t5,.L14	#, neighbors, tmp262,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:42:         return 0x005EC962u;  /* Green. */
	mv	a2,a7	# iftmp.0_41, iftmp.0_41
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:41:     if (neighbors == 4u)
	beq	s10,t0,.L14	#, neighbors, tmp264,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:44:     return 0x00FDE725u;      /* Yellow: five or more. */
	mv	a2,t1	# iftmp.0_41, iftmp.0_41
.L14:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:150:                 framebuffer[y * GRID_WIDTH + x] =
	sw	a2,0(s4)	# iftmp.0_41, *_25
	andi	a2,s1,31	#, tmp241, x
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:160:                     (neighbors == 3u) ||
	beq	s10,t5,.L15	#, neighbors, tmp262,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:160:                     (neighbors == 3u) ||
	beq	a0,zero,.L16	#, living,,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:161:                     (living && neighbors == 2u);
	bne	s10,t4,.L16	#, neighbors, tmp260,
.L15:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:164:                     next_word |= 1u << (x & 31u);
	sll	a1,t3,a2	# tmp241, tmp218, tmp258
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:164:                     next_word |= 1u << (x & 31u);
	or	s6,s6,a1	# tmp218, next_word, next_word
.L16:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:171:                 if ((x & 31u) == 31u) {
	bne	a2,t6,.L17	#, tmp241, tmp221,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:172:                     grids[next][y][x >> 5] = next_word;
	lw	a2,20(sp)		# tmp271, %sfp
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:172:                     grids[next][y][x >> 5] = next_word;
	srli	s1,s1,5	#, tmp224, x
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:172:                     grids[next][y][x >> 5] = next_word;
	add	s1,a2,s1	# tmp224, tmp230, tmp271
	slli	s1,s1,2	#, tmp231, tmp230
	add	s1,s8,s1	# tmp231, tmp232, tmp239
	sw	s6,0(s1)	# next_word, grids[next_51][y_94][_29]
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:173:                     next_word = 0u;
	li	s6,0		# next_word,
.L17:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:126:             for (uint32_t x = 0; x < GRID_WIDTH; ++x) {
	addi	s4,s4,4	#, ivtmp.24, ivtmp.24
	bne	s0,s11,.L18	#, x, tmp233,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\large_game_of_life.c:123:         for (uint32_t y = 0; y < GRID_HEIGHT; ++y) {
	li	a2,120		# tmp234,
	beq	s3,a2,.L11	#, _131, tmp234,
	mv	s2,s3	# y, _131
	j	.L13		#
	.size	main, .-main
	.bss
	.align	2
	.type	grids, @object
	.size	grids, 4800
grids:
	.zero	4800
	.ident	"GCC: (GNU) 13.4.0"
