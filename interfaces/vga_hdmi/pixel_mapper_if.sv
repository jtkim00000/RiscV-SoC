interface pixel_mapper_if #(
    parameter int NX = 64,
    parameter int NY = 64,
    parameter int ADDR_WIDTH =
        (NX * NY > 1) ? $clog2(NX * NY) : 1
) (input bit clk);

    logic [9:0] x_pix;
    logic [9:0] y_pix;
    logic cell_valid;
    logic [ADDR_WIDTH-1:0] cell_address;

    clocking pixel_mapper_cb @(posedge clk);
        default input #1step output #0;
        input cell_valid, cell_address;
        output x_pix, y_pix;
    endclocking : pixel_mapper_cb

    clocking pixel_mapper_cbm @(posedge clk);
        default input #1step;
        input x_pix, y_pix, cell_valid, cell_address;
    endclocking : pixel_mapper_cbm

    modport DUT (
        input x_pix, y_pix,
        output cell_valid, cell_address
    );

    modport TEST (clocking pixel_mapper_cb);
    modport MONITOR (clocking pixel_mapper_cbm);

endinterface : pixel_mapper_if
