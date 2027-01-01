interface display_row_reader_if #(
    parameter int NX=64,
    parameter int NY=48,
    parameter int COL_WIDTH=(NX>1)?$clog2(NX):1,
    parameter int ROW_WIDTH=(NY>1)?$clog2(NY):1
) (input bit ui_clk);

    logic reset_n;
    logic init_calib_complete;
    logic [31:0] framebuffer_base;
    logic req_ready;
    logic rsp_valid;
    logic [63:0] rsp_rdata;
    logic rsp_error;
    logic free_valid;
    logic free_bank;
    logic row_ready;
    logic req_valid;
    logic req_write;
    logic [23:0] req_word_addr;
    logic [63:0] req_wdata;
    logic [7:0] req_wstrb;
    logic rsp_ready;
    logic write_enable;
    logic write_bank;
    logic [COL_WIDTH-1:0] write_column;
    logic [31:0] write_data;
    logic free_ready;
    logic row_valid;
    logic row_bank;
    logic [ROW_WIDTH-1:0] row_number;
    logic error;

    clocking display_row_reader_cb @(posedge ui_clk);
        default input #1step output #0;
        input req_valid, req_write, req_word_addr, req_wdata, req_wstrb, rsp_ready, write_enable, write_bank, write_column, write_data, free_ready, row_valid, row_bank, row_number, error;
        output reset_n, init_calib_complete, framebuffer_base, req_ready, rsp_valid, rsp_rdata, rsp_error, free_valid, free_bank, row_ready;
    endclocking : display_row_reader_cb

    clocking display_row_reader_cbm @(posedge ui_clk);
        default input #1step;
        input reset_n, init_calib_complete, framebuffer_base, req_ready, rsp_valid, rsp_rdata, rsp_error, free_valid, free_bank, row_ready, req_valid, req_write, req_word_addr, req_wdata, req_wstrb, rsp_ready, write_enable, write_bank, write_column, write_data, free_ready, row_valid, row_bank, row_number, error;
    endclocking : display_row_reader_cbm

    modport DUT (
        input ui_clk, reset_n, init_calib_complete, framebuffer_base, req_ready, rsp_valid, rsp_rdata, rsp_error, free_valid, free_bank, row_ready,
        output req_valid, req_write, req_word_addr, req_wdata, req_wstrb, rsp_ready, write_enable, write_bank, write_column, write_data, free_ready, row_valid, row_bank, row_number, error
    );
    modport TEST (clocking display_row_reader_cb, clocking display_row_reader_cbm);
    modport MONITOR (clocking display_row_reader_cbm);
endinterface : display_row_reader_if
