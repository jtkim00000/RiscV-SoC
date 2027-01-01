	.file	"small_game_of_life.c"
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
	addi	sp,sp,-64	#,,
	lui	a2,%hi(alive.1)	# tmp208,
	li	t3,338968576		# tmp364,
	li	t4,51396608		# tmp370,
	li	t5,25165824		# tmp372,
	li	t6,12582912		# tmp374,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:61:                     alive[y][x] ? WHITE : BLACK;
	li	t0,16777216		# tmp377,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:11: {
	sw	s7,28(sp)	#,
	sw	s8,24(sp)	#,
	sw	s9,20(sp)	#,
	sw	s10,16(sp)	#,
	sw	s11,12(sp)	#,
	addi	t2,a2,%lo(alive.1)	# ivtmp.110, tmp208,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:61:                     alive[y][x] ? WHITE : BLACK;
	addi	a7,a2,%lo(alive.1)	# ivtmp.110, tmp208,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:11: {
	sw	ra,60(sp)	#,
	sw	s0,56(sp)	#,
	sw	s1,52(sp)	#,
	sw	s2,48(sp)	#,
	sw	s3,44(sp)	#,
	sw	s4,40(sp)	#,
	sw	s5,36(sp)	#,
	sw	s6,32(sp)	#,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:61:                     alive[y][x] ? WHITE : BLACK;
	li	a3,-4		# ivtmp.111,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:21:     for (uint32_t y = 0; y < GRID_HEIGHT; ++y) {
	li	a0,0		# y,
	addi	a2,a2,%lo(alive.1)	# tmp312, tmp208,
	li	s7,192		# tmp264,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:50:                 (gy == 7 && (gx == 11 || gx == 15)) ||
	li	s8,8		# tmp357,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:48:                 (gy == 6 && (gx == 10 || gx == 16 || gx == 24)) ||
	li	s9,7		# tmp359,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:46:                             gx == 22 || gx == 24)) ||
	li	s10,6		# tmp360,
	li	t1,28		# tmp361,
	li	s11,269500416		# tmp362,
	addi	t3,t3,48	#, tmp364, tmp364
	addi	t4,t4,48	#, tmp370, tmp370
	addi	t5,t5,1553	#, tmp372, tmp372
	addi	t6,t6,771	#, tmp374, tmp374
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:61:                     alive[y][x] ? WHITE : BLACK;
	addi	t0,t0,-1	#, iftmp.7_44, tmp377
.L2:
	mul	a1,a0,s7	# tmp265, y, tmp264
	li	a5,16384		# tmp266,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:22:         for (uint32_t x = 0; x < GRID_WIDTH; ++x) {
	li	a4,0		# x,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:41:                             gx == 20 || gx == 21)) ||
	li	s6,5		# tmp363,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:27:                 (gy == 0 && gx == 24) ||
	li	s5,1		# tmp365,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:29:                 (gy == 1 && (gx == 22 || gx == 24)) ||
	li	s4,2		# tmp366,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:33:                             gx == 34 || gx == 35)) ||
	li	s3,3		# tmp367,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:37:                             gx == 34 || gx == 35)) ||
	li	s2,4		# tmp368,
	li	s1,25		# tmp369,
	li	s0,24		# tmp371,
	add	a1,a1,a5	# tmp266, ivtmp.97, tmp265
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:55:             if (x == 0 || y == 0 ||
	li	ra,47		# tmp376,
.L16:
	mv	a5,a3	# gy, ivtmp.111
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:50:                 (gy == 7 && (gx == 11 || gx == 15)) ||
	bne	a3,zero,.L3	#, ivtmp.111,,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:50:                 (gy == 7 && (gx == 11 || gx == 15)) ||
	li	a5,1		# gy,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:27:                 (gy == 0 && gx == 24) ||
	bne	a4,t1,.L5	#, x, tmp361,
.L4:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:26:             alive[y][x] =
	add	a6,a7,a4	# x, tmp258, ivtmp.110
	sb	a5,0(a6)	# gy, MEM[(unsigned char *)_177]
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:55:             if (x == 0 || y == 0 ||
	beq	a4,zero,.L12	#, x,,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:55:             if (x == 0 || y == 0 ||
	beq	a0,zero,.L12	#, y,,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:55:             if (x == 0 || y == 0 ||
	beq	a4,ra,.L12	#, x, tmp376,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:56:                 x == GRID_WIDTH - 1 || y == GRID_HEIGHT - 1) {
	bne	a0,ra,.L13	#, y, tmp376,
.L12:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:57:                 framebuffer[y * GRID_WIDTH + x] = RED;
	li	a5,16711680		# tmp404,
	sw	a5,0(a1)	# tmp404, *_11
.L14:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:22:         for (uint32_t x = 0; x < GRID_WIDTH; ++x) {
	addi	a4,a4,1	#, x, x
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:22:         for (uint32_t x = 0; x < GRID_WIDTH; ++x) {
	li	a5,48		# tmp262,
	addi	a1,a1,4	#, ivtmp.97, ivtmp.97
	bne	a4,a5,.L16	#, x, tmp262,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:21:     for (uint32_t y = 0; y < GRID_HEIGHT; ++y) {
	addi	a0,a0,1	#, y, y
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:21:     for (uint32_t y = 0; y < GRID_HEIGHT; ++y) {
	addi	a7,a7,48	#, ivtmp.110, ivtmp.110
	addi	a3,a3,1	#, ivtmp.111, ivtmp.111
	bne	a0,a4,.L2	#, y, x,
	lui	t0,%hi(num_neighbors.0)	# tmp267,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:91:         for (uint32_t y = 0; y < GRID_HEIGHT; ++y) {
	li	t5,4096		# tmp347,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:109:                         alive[y][x] ? WHITE : BLACK;
	li	t6,16777216		# tmp350,
	addi	s0,t0,%lo(num_neighbors.0)	# tmp315, tmp267,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:81:                         if (row >= 0 && row < (int)GRID_HEIGHT &&
	li	t4,47		# tmp329,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:81:                         if (row >= 0 && row < (int)GRID_HEIGHT &&
	li	s1,-1		# tmp330,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:73:                     for (int dx = -1; dx <= 1; ++dx) {
	li	ra,2		# tmp281,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:82:                             col >= 0 && col < (int)GRID_WIDTH) {
	li	a3,48		# tmp333,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:91:         for (uint32_t y = 0; y < GRID_HEIGHT; ++y) {
	addi	t5,t5,-1744	#, tmp347, tmp347
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:109:                         alive[y][x] ? WHITE : BLACK;
	addi	t6,t6,-1	#, iftmp.12_46, tmp350
.L17:
	addi	s2,t0,%lo(num_neighbors.0)	# ivtmp.91, tmp267,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:68:         for (uint32_t y = 0; y < GRID_HEIGHT; ++y) {
	li	a5,0		# ivtmp.58,
.L18:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:21:     for (uint32_t y = 0; y < GRID_HEIGHT; ++y) {
	mv	a4,s2	# ivtmp.83, ivtmp.91
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:69:             for (uint32_t x = 0; x < GRID_WIDTH; ++x) {
	li	a6,0		# x,
.L23:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:70:                 num_neighbors[y][x] = 0;
	sb	zero,0(a4)	#, MEM[(unsigned char *)_164]
	addi	t3,a5,-1	#, ivtmp.74, ivtmp.58
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:72:                 for (int dy = -1; dy <= 1; ++dy) {
	li	t1,-1		# dy,
.L19:
	addi	a1,a6,-1	#, ivtmp.67, x
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:73:                     for (int dx = -1; dx <= 1; ++dx) {
	li	a7,-1		# dx,
.L21:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:74:                         if (dx == 0 && dy == 0)
	or	a0,t1,a7	# dx, tmp268, dy
	beq	a0,zero,.L20	#, tmp268,,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:81:                         if (row >= 0 && row < (int)GRID_HEIGHT &&
	bgtu	t3,t4,.L20	#, ivtmp.74, tmp329,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:81:                         if (row >= 0 && row < (int)GRID_HEIGHT &&
	beq	a1,s1,.L20	#, ivtmp.67, tmp330,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:82:                             col >= 0 && col < (int)GRID_WIDTH) {
	beq	a1,a3,.L20	#, ivtmp.67, tmp333,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:83:                             num_neighbors[y][x] += alive[row][col];
	mul	a0,t3,a3	# tmp273, ivtmp.74, tmp333
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:83:                             num_neighbors[y][x] += alive[row][col];
	lbu	s3,0(a4)	# MEM[(unsigned char *)_164], MEM[(unsigned char *)_164]
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:83:                             num_neighbors[y][x] += alive[row][col];
	add	a0,a0,t2	# ivtmp.110, tmp274, tmp273
	add	a0,a0,a1	# ivtmp.67, tmp275, tmp274
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:83:                             num_neighbors[y][x] += alive[row][col];
	lbu	a0,0(a0)	# MEM[(unsigned char *)_150], MEM[(unsigned char *)_150]
	add	a0,a0,s3	# MEM[(unsigned char *)_164], tmp280, MEM[(unsigned char *)_150]
	sb	a0,0(a4)	# tmp280, MEM[(unsigned char *)_164]
.L20:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:73:                     for (int dx = -1; dx <= 1; ++dx) {
	addi	a7,a7,1	#, dx, dx
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:73:                     for (int dx = -1; dx <= 1; ++dx) {
	addi	a1,a1,1	#, ivtmp.67, ivtmp.67
	bne	a7,ra,.L21	#, dx, tmp281,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:72:                 for (int dy = -1; dy <= 1; ++dy) {
	addi	t1,t1,1	#, dy, dy
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:72:                 for (int dy = -1; dy <= 1; ++dy) {
	addi	t3,t3,1	#, ivtmp.74, ivtmp.74
	bne	t1,ra,.L19	#, dy, tmp281,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:69:             for (uint32_t x = 0; x < GRID_WIDTH; ++x) {
	addi	a6,a6,1	#, x, x
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:69:             for (uint32_t x = 0; x < GRID_WIDTH; ++x) {
	addi	a4,a4,1	#, ivtmp.83, ivtmp.83
	bne	a6,a3,.L23	#, x, tmp333,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:68:         for (uint32_t y = 0; y < GRID_HEIGHT; ++y) {
	addi	a5,a5,1	#, ivtmp.58, ivtmp.58
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:68:         for (uint32_t y = 0; y < GRID_HEIGHT; ++y) {
	addi	s2,s2,48	#, ivtmp.91, ivtmp.91
	bne	a5,a3,.L18	#, ivtmp.58, tmp333,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:96:                     (neighbors == 3) ||
	li	a6,3		# tmp288,
.L24:
	addi	a4,a5,-48	#, ivtmp.52, ivtmp.58
.L26:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:93:                 uint8_t neighbors = num_neighbors[y][x];
	add	a1,s0,a4	# ivtmp.52, tmp285, tmp315
	lbu	a1,0(a1)	# neighbors, MEM[(unsigned char *)_88]
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:96:                     (neighbors == 3) ||
	li	a0,1		# iftmp.11_45,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:96:                     (neighbors == 3) ||
	beq	a1,a6,.L25	#, neighbors, tmp288,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:97:                     (alive[y][x] && neighbors == 2);
	add	a0,a2,a4	# ivtmp.52, tmp289, tmp312
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:96:                     (neighbors == 3) ||
	lbu	a7,0(a0)	# MEM[(unsigned char *)_138], MEM[(unsigned char *)_138]
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:96:                     (neighbors == 3) ||
	li	a0,0		# iftmp.11_45,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:96:                     (neighbors == 3) ||
	beq	a7,zero,.L25	#, MEM[(unsigned char *)_138],,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:97:                     (alive[y][x] && neighbors == 2);
	addi	a1,a1,-2	#, tmp295, neighbors
	seqz	a0,a1	# iftmp.11_45, tmp295
.L25:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:95:                 alive[y][x] =
	add	a1,a2,a4	# ivtmp.52, tmp296, tmp312
	sb	a0,0(a1)	# iftmp.11_45, MEM[(unsigned char *)_90]
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:92:             for (uint32_t x = 0; x < GRID_WIDTH; ++x) {
	addi	a4,a4,1	#, ivtmp.52, ivtmp.52
	bne	a4,a5,.L26	#, ivtmp.52, ivtmp.58,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:91:         for (uint32_t y = 0; y < GRID_HEIGHT; ++y) {
	addi	a5,a4,48	#, ivtmp.58, ivtmp.52
	bne	a5,t5,.L24	#, ivtmp.58, tmp347,
	mv	a0,t2	# ivtmp.42, ivtmp.110
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:102:         for (uint32_t y = 0; y < GRID_HEIGHT; ++y) {
	li	a4,0		# y,
	li	t1,192		# tmp308,
	li	a7,16384		# tmp310,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:106:                     framebuffer[y * GRID_WIDTH + x] = RED;
	li	t3,16711680		# tmp303,
	j	.L27		#
.L3:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:27:                 (gy == 0 && gx == 24) ||
	bne	a3,s5,.L6	#, ivtmp.111, tmp365,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:29:                 (gy == 1 && (gx == 22 || gx == 24)) ||
	addi	a6,a4,-26	#, tmp211, x
	andi	a6,a6,-3	#, tmp212, tmp211
	beq	a6,zero,.L4	#, tmp212,,
.L7:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:46:                             gx == 22 || gx == 24)) ||
	bne	a3,s10,.L10	#, ivtmp.111, tmp360,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:50:                 (gy == 7 && (gx == 11 || gx == 15)) ||
	li	a5,0		# gy,
	bgtu	a4,t1,.L4	#, x, tmp361,
	srl	a5,s11,a4	# x, tmp247, tmp362
	j	.L72		#
.L6:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:29:                 (gy == 1 && (gx == 22 || gx == 24)) ||
	bne	a3,s4,.L8	#, ivtmp.111, tmp366,
	addi	a6,a4,-16	#, _99, x
	li	a5,23		# tmp403,
	bgtu	a6,a5,.L7	#, _99, tmp403,
	srl	a6,t6,a6	# _99, tmp215, tmp374
	andi	a6,a6,1	#, tmp221, tmp215
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:50:                 (gy == 7 && (gx == 11 || gx == 15)) ||
	li	a5,1		# gy,
	bne	a6,zero,.L4	#, tmp221,,
	j	.L7		#
.L8:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:33:                             gx == 34 || gx == 35)) ||
	bne	a3,s3,.L9	#, ivtmp.111, tmp367,
	addi	a6,a4,-15	#, _103, x
	bgtu	a6,s0,.L10	#, _103, tmp371,
	srl	a6,t5,a6	# _103, tmp224, tmp372
	andi	a6,a6,1	#, tmp230, tmp224
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:50:                 (gy == 7 && (gx == 11 || gx == 15)) ||
	li	a5,1		# gy,
	bne	a6,zero,.L4	#, tmp230,,
.L10:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:48:                 (gy == 6 && (gx == 10 || gx == 16 || gx == 24)) ||
	bne	a3,s9,.L11	#, ivtmp.111, tmp359,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:50:                 (gy == 7 && (gx == 11 || gx == 15)) ||
	addi	a5,a4,-15	#, tmp250, x
	andi	a5,a5,-5	#, tmp251, tmp250
	seqz	a5,a5	# gy, tmp251
	j	.L4		#
.L9:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:37:                             gx == 34 || gx == 35)) ||
	bne	a3,s2,.L5	#, ivtmp.111, tmp368,
	bgtu	a4,s1,.L11	#, x, tmp369,
	srl	a6,t4,a4	# x, tmp233, tmp370
	andi	a6,a6,1	#, tmp239, tmp233
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:50:                 (gy == 7 && (gx == 11 || gx == 15)) ||
	li	a5,1		# gy,
	bne	a6,zero,.L4	#, tmp239,,
.L11:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:50:                 (gy == 7 && (gx == 11 || gx == 15)) ||
	li	a5,0		# gy,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:50:                 (gy == 7 && (gx == 11 || gx == 15)) ||
	bne	a3,s8,.L4	#, ivtmp.111, tmp357,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:52:                 (gy == 8 && (gx == 12 || gx == 13));
	addi	a5,a4,-16	#, tmp255, x
	sltiu	a5,a5,2	#, gy, tmp255
	j	.L4		#
.L5:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:41:                             gx == 20 || gx == 21)) ||
	bne	a3,s6,.L7	#, ivtmp.111, tmp363,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:50:                 (gy == 7 && (gx == 11 || gx == 15)) ||
	li	a5,0		# gy,
	bgtu	a4,t1,.L4	#, x, tmp361,
	srl	a5,t3,a4	# x, tmp242, tmp364
.L72:
	andi	a5,a5,1	#, gy, tmp247
	j	.L4		#
.L13:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:61:                     alive[y][x] ? WHITE : BLACK;
	li	a6,0		# iftmp.7_44,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:61:                     alive[y][x] ? WHITE : BLACK;
	beq	a5,zero,.L15	#, gy,,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:61:                     alive[y][x] ? WHITE : BLACK;
	mv	a6,t0	# iftmp.7_44, iftmp.7_44
.L15:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:60:                 framebuffer[y * GRID_WIDTH + x] =
	sw	a6,0(a1)	# iftmp.7_44, *_15
	j	.L14		#
.L32:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:104:                 if (x == 0 || y == 0 ||
	beq	a4,zero,.L33	#, y,,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:104:                 if (x == 0 || y == 0 ||
	beq	a1,t4,.L33	#, x, tmp329,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:105:                     x == GRID_WIDTH - 1 || y == GRID_HEIGHT - 1) {
	bne	a4,t4,.L29	#, y, tmp329,
.L33:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:106:                     framebuffer[y * GRID_WIDTH + x] = RED;
	sw	t3,0(a5)	# tmp303, *_27
.L30:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:103:             for (uint32_t x = 0; x < GRID_WIDTH; ++x) {
	addi	a1,a1,1	#, x, x
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:103:             for (uint32_t x = 0; x < GRID_WIDTH; ++x) {
	addi	a5,a5,4	#, ivtmp.31, ivtmp.31
	bne	a1,a3,.L32	#, x, tmp333,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:102:         for (uint32_t y = 0; y < GRID_HEIGHT; ++y) {
	addi	a4,a4,1	#, y, y
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:102:         for (uint32_t y = 0; y < GRID_HEIGHT; ++y) {
	addi	a0,a0,48	#, ivtmp.42, ivtmp.42
	beq	a4,a3,.L17	#, y, tmp333,
.L27:
	mul	a5,a4,t1	# tmp309, y, tmp308
	li	a1,0		# x,
	add	a5,a5,a7	# tmp310, ivtmp.31, tmp309
	j	.L33		#
.L29:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:109:                         alive[y][x] ? WHITE : BLACK;
	add	a6,a0,a1	# x, tmp304, ivtmp.42
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:109:                         alive[y][x] ? WHITE : BLACK;
	lbu	s2,0(a6)	# MEM[(unsigned char *)_34], MEM[(unsigned char *)_34]
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:109:                         alive[y][x] ? WHITE : BLACK;
	li	a6,0		# iftmp.12_46,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:109:                         alive[y][x] ? WHITE : BLACK;
	beq	s2,zero,.L31	#, MEM[(unsigned char *)_34],,
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:109:                         alive[y][x] ? WHITE : BLACK;
	mv	a6,t6	# iftmp.12_46, iftmp.12_46
.L31:
# C:\Users\jance\Documents\Github\RiscV-SoC\showcase_programs\c\small_game_of_life.c:108:                     framebuffer[y * GRID_WIDTH + x] =
	sw	a6,0(a5)	# iftmp.12_46, *_32
	j	.L30		#
	.size	main, .-main
	.bss
	.align	2
	.type	num_neighbors.0, @object
	.size	num_neighbors.0, 2304
num_neighbors.0:
	.zero	2304
	.type	alive.1, @object
	.size	alive.1, 2304
alive.1:
	.zero	2304
	.ident	"GCC: (GNU) 13.4.0"
