#include <stdint.h>

#define FRAMEBUFFER_BASE 0x00004000u
#define GRID_WIDTH 48u
#define GRID_HEIGHT 48u
#define WHITE 0x00ffffffu
#define BLACK 0x00000000u
#define RED 0x00FF0000u

int main(void)
{
    volatile uint32_t *const framebuffer = (volatile uint32_t *)(uintptr_t)FRAMEBUFFER_BASE;

    static uint8_t alive[GRID_HEIGHT][GRID_WIDTH];
    static uint8_t num_neighbors[GRID_HEIGHT][GRID_WIDTH];

    const int gun_x = 4;
    const int gun_y = 4;

    // init glider gun
    for (uint32_t y = 0; y < GRID_HEIGHT; ++y) {
        for (uint32_t x = 0; x < GRID_WIDTH; ++x) {
            int gx = (int)x - gun_x;
            int gy = (int)y - gun_y;

            alive[y][x] =
                (gy == 0 && gx == 24) ||

                (gy == 1 && (gx == 22 || gx == 24)) ||

                (gy == 2 && (gx == 12 || gx == 13 ||
                            gx == 20 || gx == 21 ||
                            gx == 34 || gx == 35)) ||

                (gy == 3 && (gx == 11 || gx == 15 ||
                            gx == 20 || gx == 21 ||
                            gx == 34 || gx == 35)) ||

                (gy == 4 && (gx == 0  || gx == 1 ||
                            gx == 10 || gx == 16 ||
                            gx == 20 || gx == 21)) ||

                (gy == 5 && (gx == 0  || gx == 1 ||
                            gx == 10 || gx == 14 ||
                            gx == 16 || gx == 17 ||
                            gx == 22 || gx == 24)) ||

                (gy == 6 && (gx == 10 || gx == 16 || gx == 24)) ||

                (gy == 7 && (gx == 11 || gx == 15)) ||

                (gy == 8 && (gx == 12 || gx == 13));

            // The white border is decorative; its simulation cells remain dead.
            if (x == 0 || y == 0 ||
                x == GRID_WIDTH - 1 || y == GRID_HEIGHT - 1) {
                framebuffer[y * GRID_WIDTH + x] = RED;
            } else {
                // Test this individual cell—not the array's address.
                framebuffer[y * GRID_WIDTH + x] =
                    alive[y][x] ? WHITE : BLACK;
            }
        }
    }

    while (1) {
        // Count neighbors from the current generation.
        for (uint32_t y = 0; y < GRID_HEIGHT; ++y) {
            for (uint32_t x = 0; x < GRID_WIDTH; ++x) {
                num_neighbors[y][x] = 0;

                for (int dy = -1; dy <= 1; ++dy) {
                    for (int dx = -1; dx <= 1; ++dx) {
                        if (dx == 0 && dy == 0)
                            continue;

                        // Convert before adding so negative offsets stay signed.
                        int row = (int)y + dy;
                        int col = (int)x + dx;

                        if (row >= 0 && row < (int)GRID_HEIGHT &&
                            col >= 0 && col < (int)GRID_WIDTH) {
                            num_neighbors[y][x] += alive[row][col];
                        }
                    }
                }
            }
        }

        // All counts are complete, so updating alive in place is safe.
        for (uint32_t y = 0; y < GRID_HEIGHT; ++y) {
            for (uint32_t x = 0; x < GRID_WIDTH; ++x) {
                uint8_t neighbors = num_neighbors[y][x];

                alive[y][x] =
                    (neighbors == 3) ||
                    (alive[y][x] && neighbors == 2);
            }
        }

        // Display the new generation.
        for (uint32_t y = 0; y < GRID_HEIGHT; ++y) {
            for (uint32_t x = 0; x < GRID_WIDTH; ++x) {
                if (x == 0 || y == 0 ||
                    x == GRID_WIDTH - 1 || y == GRID_HEIGHT - 1) {
                    framebuffer[y * GRID_WIDTH + x] = RED;
                } else {
                    framebuffer[y * GRID_WIDTH + x] =
                        alive[y][x] ? WHITE : BLACK;
                }
            }
        }
    }

    while (framebuffer[GRID_WIDTH * GRID_HEIGHT - 1] != WHITE) {
    }

    return 0;
}
