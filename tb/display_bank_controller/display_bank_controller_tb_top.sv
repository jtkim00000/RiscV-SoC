module display_bank_controller_tb_top;
    timeunit 1ns;timeprecision 1ps;
    import uvm_pkg::*;
    import display_bank_controller_tb_pkg::*;
    bit pixel_clk=0;
    always #20ns pixel_clk=~pixel_clk;
    display_bank_controller_if bank_if(pixel_clk);
    display_bank_controller dut0(bank_if.DUT);
    initial begin
        bank_if.reset_n='0;
        bank_if.row_valid='0;
        bank_if.row_bank='0;
        bank_if.row_number='0;
        bank_if.free_ready='0;
        bank_if.cell_read_enable='0;
        bank_if.cell_column='0;
        bank_if.row_prepare='0;
        bank_if.prepare_row='0;
        bank_if.row_done='0;
        uvm_config_db#(virtual display_bank_controller_if.TEST)::set(null,"uvm_test_top.m_top_env.m_agent.m_driver","vif",bank_if);
        uvm_config_db#(virtual display_bank_controller_if.MONITOR)::set(null,"uvm_test_top.m_top_env.m_agent.m_monitor","vif",bank_if);
        run_test("display_bank_controller_test");
    end
    initial begin #1ms;$fatal(1,"Bank controller test timed out");end
endmodule : display_bank_controller_tb_top
