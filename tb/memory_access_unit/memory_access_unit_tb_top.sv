module memory_access_unit_tb_top;
    timeunit 1ns;
    timeprecision 1ps;
    import uvm_pkg::*;
    import memory_access_unit_tb_pkg::*;

    bit clk;
    always #10ns clk = ~clk;
    memory_access_unit_if memory_access_unit_if0 (clk);
    memory_access_unit dut0 (memory_access_unit_if0.DUT);

    initial begin
        memory_access_unit_if0.reset_n = '0;
        memory_access_unit_if0.init_calib_complete = '0;
        memory_access_unit_if0.req_ready = '0;
        memory_access_unit_if0.rsp_rdata = '0;
        memory_access_unit_if0.rsp_error = '0;
        memory_access_unit_if0.rsp_valid = '0;
        memory_access_unit_if0.load = '0;
        memory_access_unit_if0.store = '0;
        memory_access_unit_if0.addr = '0;
        memory_access_unit_if0.write_data = '0;
        memory_access_unit_if0.num_bytes = '0;
        memory_access_unit_if0.sz = '0;
        uvm_config_db#(virtual memory_access_unit_if.TEST)::set(null, "uvm_test_top.m_top_env.m_agent.m_driver", "vif", memory_access_unit_if0);
        uvm_config_db#(virtual memory_access_unit_if.MONITOR)::set(null, "uvm_test_top.m_top_env.m_agent.m_monitor", "vif", memory_access_unit_if0);
        run_test("memory_access_unit_test");
    end

    initial begin
        #1ms;
        $fatal(1, "Testbench exceeded 1 ms");
    end
endmodule : memory_access_unit_tb_top
