#include <stdint.h>

#define GRID_WIDTH       160u
#define GRID_HEIGHT      120u

/* Must match FRAMEBUFFER_BASE in top.sv. */
#define FRAMEBUFFER_BASE 0x00100000u

/*
 * Store one cell per bit instead of one byte.
 *
 * 320 columns / 32 bits = 10 words per row.
 * Two generations occupy:
 *   2 * 240 * 10 * 4 = 19,200 bytes.
 *
 * Static storage places these arrays in DDR-backed .bss,
 * rather than on the stack.
 */
#define WORDS_PER_ROW (GRID_WIDTH / 32u)

_Static_assert(GRID_WIDTH % 32u == 0,
               "GRID_WIDTH must be divisible by 32");

static uint32_t grids[2][GRID_HEIGHT][WORDS_PER_ROW];

/*
 * Approximate viridis colors, stored as 0x00RRGGBB.
 * Using immediate constants avoids a constant lookup table,
 * which your current bare-metal linker does not support.
 */
static uint32_t neighbor_color(uint32_t neighbors)
{
    if (neighbors == 0u)
        return 0x00100618u;  /* Almost black-purple. */
    if (neighbors == 1u)
        return 0x00440154u;  /* Purple. */
    if (neighbors == 2u)
        return 0x003B528Bu;  /* Blue. */
    if (neighbors == 3u)
        return 0x0021918Cu;  /* Teal. */
    if (neighbors == 4u)
        return 0x005EC962u;  /* Green. */

    return 0x00FDE725u;      /* Yellow: five or more. */
}

/*
 * Deterministic pseudorandom noise.
 * Resetting the CPU reproduces the same initial pattern.
 */
static uint32_t random_next(uint32_t *state)
{
    uint32_t value = *state;

    value ^= value << 13;
    value ^= value >> 17;
    value ^= value << 5;

    *state = value;
    return value;
}

/*
 * Outside the grid is permanently dead.
 * Check signed coordinates before using them as array indices.
 */
static uint32_t cell_alive(uint32_t generation, int x, int y)
{
    if (x < 0 || x >= (int)GRID_WIDTH ||
        y < 0 || y >= (int)GRID_HEIGHT) {
        return 0u;
    }

    uint32_t column = (uint32_t)x;
    uint32_t word = grids[generation][(uint32_t)y][column >> 5];

    return (word >> (column & 31u)) & 1u;
}

int main(void)
{
    /*
     * Each volatile assignment becomes a CPU store to DDR.
     * The display reader fetches these same 32-bit RGB cells.
     */
    volatile uint32_t *const framebuffer =
        (volatile uint32_t *)(uintptr_t)FRAMEBUFFER_BASE;

    uint32_t random_state = 0x6D2B79F5u;
    uint32_t current = 0u;

    /*
     * Initialize independent noise across the entire grid.
     * 90 / 256 gives approximately 35% live cells.
     *
     * Build each packed word locally, then store it once.
     */
    for (uint32_t y = 0; y < GRID_HEIGHT; ++y) {
        for (uint32_t word = 0; word < WORDS_PER_ROW; ++word) {
            uint32_t packed = 0u;

            for (uint32_t bit = 0; bit < 32u; ++bit) {
                uint32_t noise = random_next(&random_state);

                if ((noise & 255u) < 90u)
                    packed |= 1u << bit;
            }

            grids[0][y][word] = packed;
            grids[1][y][word] = 0u;
        }
    }

    for (;;) {
        uint32_t next = current ^ 1u;

        /*
         * Read only the current generation while writing the
         * next generation into the other array.
         *
         * This avoids needing a separate neighbor-count array.
         */
        for (uint32_t y = 0; y < GRID_HEIGHT; ++y) {
            uint32_t next_word = 0u;

            for (uint32_t x = 0; x < GRID_WIDTH; ++x) {
                int column = (int)x;
                int row = (int)y;

                uint32_t neighbors =
                    cell_alive(current, column - 1, row - 1) +
                    cell_alive(current, column,     row - 1) +
                    cell_alive(current, column + 1, row - 1) +
                    cell_alive(current, column - 1, row)     +
                    cell_alive(current, column + 1, row)     +
                    cell_alive(current, column - 1, row + 1) +
                    cell_alive(current, column,     row + 1) +
                    cell_alive(current, column + 1, row + 1);

                uint32_t living =
                    cell_alive(current, column, row);

                /*
                 * Render the current generation using counts
                 * from that same generation.
                 *
                 * Dead cells stay dark; live cells become
                 * brighter and more yellow with more neighbors.
                 */
                framebuffer[y * GRID_WIDTH + x] =
                    living ? neighbor_color(neighbors)
                           : 0x00080B10u;

                /*
                 * Conway's rules:
                 * - Birth with exactly three neighbors.
                 * - Survival with two or three neighbors.
                 */
                uint32_t survives =
                    (neighbors == 3u) ||
                    (living && neighbors == 2u);

                if (survives)
                    next_word |= 1u << (x & 31u);

                /*
                 * Commit all 32 next-generation cells together.
                 * Every destination word is overwritten, so
                 * clearing the next array is unnecessary.
                 */
                if ((x & 31u) == 31u) {
                    grids[next][y][x >> 5] = next_word;
                    next_word = 0u;
                }
            }
        }

        current = next;
    }
}