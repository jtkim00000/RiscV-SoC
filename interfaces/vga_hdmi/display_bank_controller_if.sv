interface display_bank_controller_if #(
    parameter int NX=64,
    parameter int NY=48,
    parameter int COL_WIDTH=(NX>1)?$clog2(NX):1,
    parameter int ROW_WIDTH=(NY>1)?$clog2(NY):1
) (input bit pixel_clk);

    logic reset_n;
    logic row_valid;
    logic row_bank;
    logic [ROW_WIDTH-1:0] row_number;
    logic free_ready;
    logic cell_read_enable;
    logic [COL_WIDTH-1:0] cell_column;
    logic row_prepare;
    logic [ROW_WIDTH-1:0] prepare_row;
    logic row_done;
    logic row_ready;
    logic free_valid;
    logic free_bank;
    logic read_enable;
    logic read_bank;
    logic [COL_WIDTH-1:0] read_column;
    logic pixel_data_valid;
    logic underflow;

    clocking display_bank_controller_cb @(posedge pixel_clk);
        default input #1step output #0;
        input row_ready, free_valid, free_bank, read_enable, read_bank, read_column, pixel_data_valid, underflow;
        output reset_n, row_valid, row_bank, row_number, free_ready, cell_read_enable, cell_column, row_prepare, prepare_row, row_done;
    endclocking : display_bank_controller_cb
    clocking display_bank_controller_cbm @(posedge pixel_clk);
        default input #1step;
        input reset_n, row_valid, row_bank, row_number, free_ready, cell_read_enable, cell_column, row_prepare, prepare_row, row_done, row_ready, free_valid, free_bank, read_enable, read_bank, read_column, pixel_data_valid, underflow;
    endclocking : display_bank_controller_cbm
    modport DUT (
        input pixel_clk, reset_n, row_valid, row_bank, row_number, free_ready, cell_read_enable, cell_column, row_prepare, prepare_row, row_done,
        output row_ready, free_valid, free_bank, read_enable, read_bank, read_column, pixel_data_valid, underflow
    );
    modport TEST (clocking display_bank_controller_cb);
    modport MONITOR (clocking display_bank_controller_cbm);
endinterface : display_bank_controller_if
