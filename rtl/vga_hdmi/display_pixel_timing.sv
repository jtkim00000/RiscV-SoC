// Pixel-clock events for the two-bank row buffer. Coordinates include blanking.
module display_pixel_timing #(
    parameter int NX = 64,
    parameter int NY = 48,
    parameter int COL_WIDTH = (NX > 1) ? $clog2(NX) : 1,
    parameter int ROW_WIDTH = (NY > 1) ? $clog2(NY) : 1
) (
    input logic reset,
    input logic [9:0] scan_x,
    input logic [9:0] scan_y,
    output logic cell_read_enable,
    output logic [COL_WIDTH-1:0] cell_column,
    output logic row_prepare,
    output logic [ROW_WIDTH-1:0] prepare_row,
    output logic row_done
);
    // Match pixel_mapper's centered, square, integer scaling.
    localparam int SCALE = ((640 / NX) < (480 / NY)) ? (640 / NX) : (480 / NY);
    localparam int X_OFFSET = (640 - NX * SCALE) / 2;
    localparam int Y_OFFSET = (480 - NY * SCALE) / 2;

    initial begin
        if (NX < 1 || NX > 640 || NY < 1 || NY > 480)
            $fatal(1, "Display grid must fit within 640x480");
        if (COL_WIDTH < ((NX > 1) ? $clog2(NX) : 1) ||
            ROW_WIDTH < ((NY > 1) ? $clog2(NY) : 1))
            $fatal(1, "Display timing index width is too small");
    end

    int next_scan_y;
    always_comb begin
        next_scan_y = (scan_y == 524) ? 0 : int'(scan_y) + 1;
        cell_read_enable = !reset &&
            (int'(scan_x) >= X_OFFSET) && (int'(scan_x) < X_OFFSET + NX * SCALE) &&
            (int'(scan_y) >= Y_OFFSET) && (int'(scan_y) < Y_OFFSET + NY * SCALE);
        cell_column = '0;
        if (cell_read_enable)
            cell_column = COL_WIDTH'((int'(scan_x) - X_OFFSET) / SCALE);

        // Leave most of horizontal blanking for returning/accepting bank tokens.
        // The controller samples this before the next scanline's first pixel.
        row_prepare = !reset && (scan_x == 798) &&
            (next_scan_y >= Y_OFFSET) && (next_scan_y < Y_OFFSET + NY * SCALE) &&
            (((next_scan_y - Y_OFFSET) % SCALE) == 0);
        prepare_row = '0;
        if (row_prepare)
            prepare_row = ROW_WIDTH'((next_scan_y - Y_OFFSET) / SCALE);

        // After the final pixel of the final scaled scanline, including SCALE=1.
        row_done = !reset && (scan_x == 640) &&
            (int'(scan_y) >= Y_OFFSET) && (int'(scan_y) < Y_OFFSET + NY * SCALE) &&
            (((int'(scan_y) - Y_OFFSET + 1) % SCALE) == 0);
    end
endmodule : display_pixel_timing
