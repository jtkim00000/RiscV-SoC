module ddr3_clock_domain_tb_top;
    timeunit 1ns;
    timeprecision 1ps;
    import uvm_pkg::*;
    import ddr3_clock_domain_tb_pkg::*;
    parameter int unsigned ADDR_WIDTH = 4;
    bit clk_100Mhz, ui_clk;
    int unsigned cpu_half_period_ns = 5, ddr_half_period_ns = 7;
    ddr3_clock_domain_if ddr3_clock_domain_if0 (clk_100Mhz, ui_clk);
    ddr3_clock_domain #(.ADDR_WIDTH(ADDR_WIDTH)) dut0 (ddr3_clock_domain_if0.DUT);

    initial begin
        void'($value$plusargs("CPU_HALF_PERIOD_NS=%d", cpu_half_period_ns));
        void'($value$plusargs("DDR_HALF_PERIOD_NS=%d", ddr_half_period_ns));
        if (!cpu_half_period_ns || !ddr_half_period_ns) $fatal(1, "Clock periods must be positive");
        $display("CDC clocks: CPU half-period=%0d ns, DDR half-period=%0d ns", cpu_half_period_ns, ddr_half_period_ns);
        fork
            forever #(cpu_half_period_ns * 1ns) clk_100Mhz = ~clk_100Mhz;
            forever #(ddr_half_period_ns * 1ns) ui_clk = ~ui_clk;
        join
    end

    initial begin
        ddr3_clock_domain_if0.cpu_reset_n = '0;
        ddr3_clock_domain_if0.ui_reset_n = '0;
        ddr3_clock_domain_if0.cpu_req_valid = '0;
        ddr3_clock_domain_if0.cpu_req_write = '0;
        ddr3_clock_domain_if0.cpu_req_word_addr = '0;
        ddr3_clock_domain_if0.cpu_req_wdata = '0;
        ddr3_clock_domain_if0.cpu_req_wstrb = '0;
        ddr3_clock_domain_if0.cpu_rsp_ready = '0;
        ddr3_clock_domain_if0.ddr_req_ready = '0;
        ddr3_clock_domain_if0.ddr_rsp_valid = '0;
        ddr3_clock_domain_if0.ddr_rsp_rdata = '0;
        ddr3_clock_domain_if0.ddr_rsp_error = '0;
        ddr3_clock_domain_if0.ddr_init_calib_complete = '0;
        uvm_config_db#(virtual ddr3_clock_domain_if.TEST)::set(null, "uvm_test_top.m_top_env.m_agent.m_driver", "vif", ddr3_clock_domain_if0);
        uvm_config_db#(virtual ddr3_clock_domain_if.MONITOR)::set(null, "uvm_test_top.m_top_env.m_agent.m_monitor", "vif", ddr3_clock_domain_if0);
        uvm_config_db#(int unsigned)::set(null, "uvm_test_top.m_top_env.*", "depth", 1 << ADDR_WIDTH);
        run_test("ddr3_clock_domain_test");
    end

    initial begin
        #5ms;
        $fatal(1, "Clock-domain UVM test exceeded 5 ms");
    end
endmodule : ddr3_clock_domain_tb_top
