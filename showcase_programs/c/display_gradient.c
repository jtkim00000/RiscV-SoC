/*
 * Draw a bordered color gradient by writing directly to the display framebuffer.
 *
 * There is no operating system, graphics library, or special display instruction.
 * The display hardware reads a fixed region of DDR3. This C program writes that
 * same region using normal RISC-V store instructions. In that sense we access
 * the display through its memory mapping; these locations hold pixel/cell data,
 * rather than peripheral control registers.
 *
 * Match these constants to FRAMEBUFFER_BASE, VIDEO_NX, and VIDEO_NY in top.sv.
 * The current 64x48 grid is scaled to 640x480: each cell covers 10x10 pixels.
 */
#include <stdint.h>

#define FRAMEBUFFER_BASE 0x00004000u
#define GRID_WIDTH 64u
#define GRID_HEIGHT 48u
#define WHITE 0x00ffffffu

int main(void)
{
    /*
     * Convert the numeric byte address 0x4000 into a pointer to 32-bit cells.
     * This cast does NOT allocate an array or copy anything into DDR3. It tells
     * the compiler where existing hardware-backed memory is located.
     *
     * uintptr_t is an integer type capable of holding a pointer. With our RV32
     * ILP32 build, pointers and uint32_t values are both 32 bits wide.
     *
     * volatile applies to the pointed-to cells: each C access must remain a
     * real memory access because display hardware can observe these locations.
     * Without it, the optimizer could discard writes that ordinary C code never
     * reads. const applies to the pointer itself: its base stays at 0x4000.
     *
     * volatile is NOT a CPU memory fence. This example relies on the current
     * uncached, blocking memory path. More advanced caching/reordering would
     * require appropriate hardware ordering support as well.
     */
    volatile uint32_t *const framebuffer =
        (volatile uint32_t *)(uintptr_t)FRAMEBUFFER_BASE;

    for (uint32_t y = 0; y < GRID_HEIGHT; ++y) {
        for (uint32_t x = 0; x < GRID_WIDTH; ++x) {
            /* Make an RGB color using integer arithmetic only.
             * The display uses bits [23:16]=red, [15:8]=green, [7:0]=blue.
             * The top eight bits of the 32-bit framebuffer cell are unused.
             * These expressions are computed in registers; no color table
             * needs to be loaded from instruction ROM or initialized DDR.
             */
            uint32_t red = x << 2;
            uint32_t green = y * 5u;
            uint32_t blue = (x ^ y) << 2;
            uint32_t rgb = (red << 16) | (green << 8) | blue;

            // Give the outside cells a white border.
            if (x == 0 || y == 0 || x == GRID_WIDTH - 1 || y == GRID_HEIGHT - 1)
                rgb = WHITE;

            /* THIS ASSIGNMENT WRITES TO THE MEMORY-MAPPED FRAMEBUFFER.
             *
             * C pointer indexing automatically scales by the element size:
             *   cell_index   = y * 64 + x
             *   byte_address = 0x4000 + cell_index * sizeof(uint32_t)
             *                = 0x4000 + 4 * (y * 64 + x)
             *
             * Examples: (0,0) -> 0x4000, (1,0) -> 0x4004,
             *           (0,1) -> 0x4100, (63,47) -> 0x6ffc.
             * Do not multiply the index by four in the expression below;
             * pointer indexing already performs that scaling.
             *
             * The generated code eventually executes SW with this address and
             * rgb as the write data. The CPU memory-access unit, CDC bridge,
             * and DDR arbiter handle the transaction and any pipeline stalls.
             * The display reader independently fetches the cells for scanning.
             */
            framebuffer[y * GRID_WIDTH + x] = rgb;
        }
    }

    /* This expression READS the final cell: it produces an ordinary LW at
     * byte address 0x6ffc. volatile forces a fresh read on each iteration.
     * The border made that cell WHITE, so the loop should finish immediately
     * once the completed stores can be read back. This is a small readback
     * check, not a "frame displayed" acknowledgement or a vertical-sync wait.
     */
    while (framebuffer[GRID_WIDTH * GRID_HEIGHT - 1] != WHITE) {
    }

    /* Returning does not exit to an OS. startup.S called main and catches the
     * return with a permanent JAL loop. No ECALL, EBREAK, or FENCE is needed.
     * The independently running display continues scanning the saved image.
     */
    return 0;
}
