interface ddr3_arbiter_if (input bit ui_clk);

    logic reset_n;
    logic cpu_req_valid;
    logic cpu_req_ready;
    logic cpu_req_write;
    logic [23:0] cpu_req_word_addr;
    logic [63:0] cpu_req_wdata;
    logic [7:0] cpu_req_wstrb;
    logic cpu_rsp_valid;
    logic cpu_rsp_ready;
    logic [63:0] cpu_rsp_rdata;
    logic cpu_rsp_error;
    logic display_req_valid;
    logic display_req_ready;
    logic display_req_write;
    logic [23:0] display_req_word_addr;
    logic [63:0] display_req_wdata;
    logic [7:0] display_req_wstrb;
    logic display_rsp_valid;
    logic display_rsp_ready;
    logic [63:0] display_rsp_rdata;
    logic display_rsp_error;
    logic req_valid;
    logic req_ready;
    logic req_write;
    logic [23:0] req_word_addr;
    logic [63:0] req_wdata;
    logic [7:0] req_wstrb;
    logic rsp_valid;
    logic rsp_ready;
    logic [63:0] rsp_rdata;
    logic rsp_error;

    clocking ddr3_arbiter_cb @(posedge ui_clk);
        default input #1step output #0;
        input cpu_req_ready, cpu_rsp_valid, cpu_rsp_rdata, cpu_rsp_error, display_req_ready, display_rsp_valid, display_rsp_rdata, display_rsp_error, req_valid, req_write, req_word_addr, req_wdata, req_wstrb, rsp_ready;
        output reset_n, cpu_req_valid, cpu_req_write, cpu_req_word_addr, cpu_req_wdata, cpu_req_wstrb, cpu_rsp_ready, display_req_valid, display_req_write, display_req_word_addr, display_req_wdata, display_req_wstrb, display_rsp_ready, req_ready, rsp_valid, rsp_rdata, rsp_error;
    endclocking : ddr3_arbiter_cb
    clocking ddr3_arbiter_cbm @(posedge ui_clk);
        default input #1step;
        input reset_n, cpu_req_valid, cpu_req_ready, cpu_req_write, cpu_req_word_addr, cpu_req_wdata, cpu_req_wstrb, cpu_rsp_valid, cpu_rsp_ready, cpu_rsp_rdata, cpu_rsp_error, display_req_valid, display_req_ready, display_req_write, display_req_word_addr, display_req_wdata, display_req_wstrb, display_rsp_valid, display_rsp_ready, display_rsp_rdata, display_rsp_error, req_valid, req_ready, req_write, req_word_addr, req_wdata, req_wstrb, rsp_valid, rsp_ready, rsp_rdata, rsp_error;
    endclocking : ddr3_arbiter_cbm
    modport DUT (
        input ui_clk, reset_n, cpu_req_valid, cpu_req_write, cpu_req_word_addr, cpu_req_wdata, cpu_req_wstrb, cpu_rsp_ready, display_req_valid, display_req_write, display_req_word_addr, display_req_wdata, display_req_wstrb, display_rsp_ready, req_ready, rsp_valid, rsp_rdata, rsp_error,
        output cpu_req_ready, cpu_rsp_valid, cpu_rsp_rdata, cpu_rsp_error, display_req_ready, display_rsp_valid, display_rsp_rdata, display_rsp_error, req_valid, req_write, req_word_addr, req_wdata, req_wstrb, rsp_ready
    );
    modport TEST (clocking ddr3_arbiter_cb, clocking ddr3_arbiter_cbm);
    modport MONITOR (clocking ddr3_arbiter_cbm);
endinterface : ddr3_arbiter_if
