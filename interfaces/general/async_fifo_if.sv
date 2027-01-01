interface async_fifo_if #(parameter int DATA_WIDTH = 7)
    (input bit write_clk, input bit read_clk);
    logic write_reset_n, read_reset_n;
    logic write_valid, write_ready;
    logic [DATA_WIDTH-1:0] write_data;
    logic read_valid, read_ready;
    logic [DATA_WIDTH-1:0] read_data;

    clocking async_fifo_write_cb @(posedge write_clk);
        default input #1step output #0;
        input write_ready;
        output write_reset_n, write_valid, write_data;
    endclocking
    clocking async_fifo_read_cb @(posedge read_clk);
        default input #1step output #0;
        input read_valid, read_data;
        output read_reset_n, read_ready;
    endclocking
    clocking async_fifo_write_cbm @(posedge write_clk);
        default input #1step;
        input write_reset_n, read_reset_n, write_valid, write_ready, write_data;
    endclocking
    clocking async_fifo_read_cbm @(posedge read_clk);
        default input #1step;
        input write_reset_n, read_reset_n, read_valid, read_ready, read_data;
    endclocking
    modport DUT(input write_clk, read_clk, write_reset_n, read_reset_n,
        write_valid, write_data, read_ready,
        output write_ready, read_valid, read_data);
    modport TEST(clocking async_fifo_write_cb, clocking async_fifo_read_cb,
        clocking async_fifo_write_cbm, clocking async_fifo_read_cbm);
    modport MONITOR(clocking async_fifo_write_cbm, clocking async_fifo_read_cbm);
endinterface : async_fifo_if
