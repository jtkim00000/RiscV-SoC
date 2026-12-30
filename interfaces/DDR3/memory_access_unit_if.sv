interface memory_access_unit_if (input bit clk);

    logic reset_n;

    // CPU signals
    logic load, store, sz;
    logic [31:0] addr, write_data, read_data;
    logic [1:0] num_bytes;
    logic mem_stall, error;

    // DDR3 wrapper signals
    logic init_calib_complete;
    logic req_valid, req_ready, req_write;
    logic [23:0] req_word_addr;
    logic [63:0] req_wdata;
    logic [7:0] req_wstrb;
    logic rsp_valid, rsp_ready, rsp_error;
    logic [63:0] rsp_rdata;

    clocking memory_access_unit_cb @(posedge clk);
        default input #1step output #0;
        input read_data, mem_stall, error;
        input req_valid, req_write, req_word_addr, req_wdata, req_wstrb, rsp_ready;
        output reset_n, load, store, addr, write_data, num_bytes, sz;
        output init_calib_complete, req_ready, rsp_valid, rsp_rdata, rsp_error;
    endclocking : memory_access_unit_cb

    modport DUT (
        input clk, reset_n, load, store, addr, write_data, num_bytes, sz,
        input init_calib_complete, req_ready, rsp_valid, rsp_rdata, rsp_error,
        output read_data, mem_stall, error,
        output req_valid, req_write, req_word_addr, req_wdata, req_wstrb, rsp_ready
    );

    clocking memory_access_unit_cbm @(posedge clk);
        default input #1step;
        input reset_n, load, store, addr, write_data, num_bytes, sz;
        input read_data, mem_stall, error;
        input init_calib_complete, req_valid, req_ready, req_write, req_word_addr;
        input req_wdata, req_wstrb, rsp_valid, rsp_ready, rsp_rdata, rsp_error;
    endclocking : memory_access_unit_cbm

    // The wrapper responder also samples pre-edge handshakes through cbm.
    modport TEST (clocking memory_access_unit_cb, clocking memory_access_unit_cbm);
    modport MONITOR (clocking memory_access_unit_cbm);

endinterface : memory_access_unit_if
