module ddr3_arbiter_tb_top;
    timeunit 1ns;timeprecision 1ps;
    import uvm_pkg::*;
    import ddr3_arbiter_tb_pkg::*;
    bit ui_clk=0;
    always #5ns ui_clk=~ui_clk;
    ddr3_arbiter_if arbiter_if(ui_clk);
    ddr3_arbiter dut(arbiter_if.DUT);
    initial begin
        arbiter_if.reset_n='0;
        arbiter_if.cpu_req_valid='0;
        arbiter_if.cpu_req_write='0;
        arbiter_if.cpu_req_word_addr='0;
        arbiter_if.cpu_req_wdata='0;
        arbiter_if.cpu_req_wstrb='0;
        arbiter_if.cpu_rsp_ready='0;
        arbiter_if.display_req_valid='0;
        arbiter_if.display_req_write='0;
        arbiter_if.display_req_word_addr='0;
        arbiter_if.display_req_wdata='0;
        arbiter_if.display_req_wstrb='0;
        arbiter_if.display_rsp_ready='0;
        arbiter_if.req_ready='0;
        arbiter_if.rsp_valid='0;
        arbiter_if.rsp_rdata='0;
        arbiter_if.rsp_error='0;
        uvm_config_db#(virtual ddr3_arbiter_if.TEST)::set(null,"uvm_test_top.m_top_env.m_agent.m_driver","vif",arbiter_if);
        uvm_config_db#(virtual ddr3_arbiter_if.MONITOR)::set(null,"uvm_test_top.m_top_env.m_agent.m_monitor","vif",arbiter_if);
        run_test("ddr3_arbiter_test");
    end
    initial begin #1ms;$fatal(1,"Arbiter test timeout");end
endmodule : ddr3_arbiter_tb_top
