module pixel_mapper #(
    parameter int NX = 64,
    parameter int NY = 64,
    parameter int ADDR_WIDTH =
        (NX * NY > 1) ? $clog2(NX * NY) : 1
) (
    input logic [9:0] x_pix,
    input logic [9:0] y_pix,
    output logic cell_valid,
    output logic [ADDR_WIDTH-1:0] cell_address
);

    localparam logic [9:0] x_scale = 10'd640 / NX;
    localparam logic [9:0] y_scale = 10'd480 / NY;

    localparam logic [9:0] scale = (x_scale < y_scale) ? x_scale : y_scale;

    localparam int IMAGE_WIDTH  = NX * scale;
    localparam int IMAGE_HEIGHT = NY * scale;

    localparam int X_OFFSET = (640 - IMAGE_WIDTH) / 2;
    localparam int Y_OFFSET = (480 - IMAGE_HEIGHT) / 2;

    initial begin
        if (NX < 1 || NY < 1 || NX > 640 || NY > 480)
            $fatal(1, "Pixel grid must fit within 640x480 with a positive integer scale");
        if (ADDR_WIDTH < ((NX * NY > 1) ? $clog2(NX * NY) : 1))
            $fatal(1, "ADDR_WIDTH is too small for the pixel grid");
    end

    logic [9:0] x_cell;
    logic [9:0] y_cell;

    assign cell_valid = (x_pix >= X_OFFSET) && (x_pix < X_OFFSET + IMAGE_WIDTH) && (y_pix >= Y_OFFSET) && (y_pix < Y_OFFSET + IMAGE_HEIGHT);

    assign x_cell = cell_valid ? (x_pix - X_OFFSET) / scale : '0;
    assign y_cell = cell_valid ? (y_pix - Y_OFFSET) / scale : '0;

    assign cell_address = x_cell + y_cell * NX;

endmodule : pixel_mapper