module display_row_reader_tb_top;
    timeunit 1ns; timeprecision 1ps;
    import uvm_pkg::*;
    import display_row_reader_tb_pkg::*;
    bit ui_clk=0;
    always #3ns ui_clk=~ui_clk;
    display_row_reader_if reader_if(ui_clk);
    display_row_reader dut0(reader_if.DUT);
    initial begin
        reader_if.reset_n='0;
        reader_if.init_calib_complete='0;
        reader_if.framebuffer_base='0;
        reader_if.req_ready='0;
        reader_if.rsp_valid='0;
        reader_if.rsp_rdata='0;
        reader_if.rsp_error='0;
        reader_if.free_valid='0;
        reader_if.free_bank='0;
        reader_if.row_ready='0;
        uvm_config_db#(virtual display_row_reader_if.TEST)::set(null,"uvm_test_top.m_top_env.m_agent.m_driver","vif",reader_if);
        uvm_config_db#(virtual display_row_reader_if.MONITOR)::set(null,"uvm_test_top.m_top_env.m_agent.m_monitor","vif",reader_if);
        run_test("display_row_reader_test");
    end
    initial begin #10ms; $fatal(1,"Row-reader test timed out"); end
endmodule : display_row_reader_tb_top
