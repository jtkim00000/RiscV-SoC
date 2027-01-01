interface display_buffer_if #(
    parameter int NX = 64,
    parameter int COL_WIDTH = (NX > 1) ? $clog2(NX) : 1
) (input bit ui_clk, input bit pixel_clk);

    logic write_enable, write_bank;
    logic [COL_WIDTH-1:0] write_column;
    logic [31:0] write_data;
    logic read_enable, read_bank;
    logic [COL_WIDTH-1:0] read_column;
    logic [31:0] read_data;

    clocking display_buffer_write_cb @(posedge ui_clk);
        default input #1step output #0;
        output write_enable, write_bank, write_column, write_data;
    endclocking : display_buffer_write_cb

    clocking display_buffer_read_cb @(posedge pixel_clk);
        default input #1step output #0;
        input read_data;
        output read_enable, read_bank, read_column;
    endclocking : display_buffer_read_cb

    clocking display_buffer_write_cbm @(posedge ui_clk);
        default input #1step;
        input write_enable, write_bank, write_column, write_data;
    endclocking : display_buffer_write_cbm

    clocking display_buffer_read_cbm @(posedge pixel_clk);
        default input #1step;
        input read_enable, read_bank, read_column, read_data;
    endclocking : display_buffer_read_cbm

    modport DUT (
        input ui_clk, pixel_clk,
        input write_enable, write_bank, write_column, write_data,
        input read_enable, read_bank, read_column,
        output read_data
    );
    modport TEST (clocking display_buffer_write_cb, clocking display_buffer_read_cb);
    modport MONITOR (clocking display_buffer_write_cbm, clocking display_buffer_read_cbm);
endinterface : display_buffer_if
