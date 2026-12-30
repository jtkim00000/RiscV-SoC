interface ddr3_clock_domain_if (input bit clk_100Mhz, input bit ui_clk);

    // CPU clock domain
    logic  cpu_reset_n;
    logic  cpu_req_valid;
    logic  cpu_req_write;
    logic [23:0] cpu_req_word_addr;
    logic [63:0] cpu_req_wdata;
    logic [7:0] cpu_req_wstrb;
    logic  cpu_rsp_ready;
    logic  cpu_req_ready;
    logic  cpu_rsp_valid;
    logic [63:0] cpu_rsp_rdata;
    logic  cpu_rsp_error;
    logic  cpu_init_calib_complete;

    // DDR ui_clk domain
    logic  ui_reset_n;
    logic  ddr_req_ready;
    logic  ddr_rsp_valid;
    logic [63:0] ddr_rsp_rdata;
    logic  ddr_rsp_error;
    logic  ddr_init_calib_complete;
    logic  ddr_req_valid;
    logic  ddr_req_write;
    logic [23:0] ddr_req_word_addr;
    logic [63:0] ddr_req_wdata;
    logic [7:0] ddr_req_wstrb;
    logic  ddr_rsp_ready;

    clocking ddr3_clock_domain_cpu_cb @(posedge clk_100Mhz);
        default input #1step output #0;
        input cpu_req_ready, cpu_rsp_valid, cpu_rsp_rdata, cpu_rsp_error, cpu_init_calib_complete;
        output cpu_reset_n, cpu_req_valid, cpu_req_write, cpu_req_word_addr, cpu_req_wdata, cpu_req_wstrb, cpu_rsp_ready;
    endclocking : ddr3_clock_domain_cpu_cb

    clocking ddr3_clock_domain_cpu_cbm @(posedge clk_100Mhz);
        default input #1step;
        input cpu_reset_n, ui_reset_n;
        input cpu_req_ready, cpu_rsp_valid, cpu_rsp_rdata, cpu_rsp_error, cpu_init_calib_complete, cpu_req_valid, cpu_req_write, cpu_req_word_addr, cpu_req_wdata, cpu_req_wstrb, cpu_rsp_ready;
    endclocking : ddr3_clock_domain_cpu_cbm

    clocking ddr3_clock_domain_ddr_cb @(posedge ui_clk);
        default input #1step output #0;
        input ddr_req_valid, ddr_req_write, ddr_req_word_addr, ddr_req_wdata, ddr_req_wstrb, ddr_rsp_ready;
        output ui_reset_n, ddr_req_ready, ddr_rsp_valid, ddr_rsp_rdata, ddr_rsp_error, ddr_init_calib_complete;
    endclocking : ddr3_clock_domain_ddr_cb

    clocking ddr3_clock_domain_ddr_cbm @(posedge ui_clk);
        default input #1step;
        input cpu_reset_n, ui_reset_n;
        input ddr_req_valid, ddr_req_write, ddr_req_word_addr, ddr_req_wdata, ddr_req_wstrb, ddr_rsp_ready, ddr_req_ready, ddr_rsp_valid, ddr_rsp_rdata, ddr_rsp_error, ddr_init_calib_complete;
    endclocking : ddr3_clock_domain_ddr_cbm

    modport DUT (
        input clk_100Mhz, ui_clk,
        input cpu_reset_n, cpu_req_valid, cpu_req_write, cpu_req_word_addr, cpu_req_wdata, cpu_req_wstrb, cpu_rsp_ready, ui_reset_n, ddr_req_ready, ddr_rsp_valid, ddr_rsp_rdata, ddr_rsp_error, ddr_init_calib_complete,
        output cpu_req_ready, cpu_rsp_valid, cpu_rsp_rdata, cpu_rsp_error, cpu_init_calib_complete, ddr_req_valid, ddr_req_write, ddr_req_word_addr, ddr_req_wdata, ddr_req_wstrb, ddr_rsp_ready
    );

    modport TEST (
        clocking ddr3_clock_domain_cpu_cb, clocking ddr3_clock_domain_ddr_cb,
        clocking ddr3_clock_domain_cpu_cbm, clocking ddr3_clock_domain_ddr_cbm
    );
    modport MONITOR (clocking ddr3_clock_domain_cpu_cbm, clocking ddr3_clock_domain_ddr_cbm);

endinterface : ddr3_clock_domain_if
