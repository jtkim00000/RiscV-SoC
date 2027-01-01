module display_buffer_tb_top;
    timeunit 1ns; timeprecision 1ps;
    import uvm_pkg::*;
    import display_buffer_tb_pkg::*;
    bit ui_clk=0, pixel_clk=0;
    int unsigned ui_half_period_ns=3, pixel_half_period_ns=20;
    display_buffer_if #(BUFFER_NX) display_buffer_if0(ui_clk,pixel_clk);
    display_buffer #(.NX(BUFFER_NX)) dut0(display_buffer_if0.DUT);

    initial begin
        if(!$value$plusargs("UI_HALF_PERIOD_NS=%d",ui_half_period_ns)) ui_half_period_ns=3;
        if(!$value$plusargs("PIXEL_HALF_PERIOD_NS=%d",pixel_half_period_ns)) pixel_half_period_ns=20;
        if(!ui_half_period_ns || !pixel_half_period_ns) $fatal(1,"Clock periods must be positive");
        $display("Buffer clocks: UI half-period=%0d ns, pixel half-period=%0d ns",ui_half_period_ns,pixel_half_period_ns);
        fork
            forever #(ui_half_period_ns*1ns) ui_clk=~ui_clk;
            forever #(pixel_half_period_ns*1ns) pixel_clk=~pixel_clk;
        join
    end
    initial begin
        display_buffer_if0.write_enable=0;
        display_buffer_if0.write_bank=0;
        display_buffer_if0.write_column=0;
        display_buffer_if0.write_data=0;
        display_buffer_if0.read_enable=0;
        display_buffer_if0.read_bank=0;
        display_buffer_if0.read_column=0;
        uvm_config_db#(virtual display_buffer_if #(BUFFER_NX).TEST)::set(null,"uvm_test_top.m_top_env.m_agent.m_driver","vif",display_buffer_if0);
        uvm_config_db#(virtual display_buffer_if #(BUFFER_NX).MONITOR)::set(null,"uvm_test_top.m_top_env.m_agent.m_monitor","vif",display_buffer_if0);
        run_test("display_buffer_test");
    end
    initial begin #1ms; $fatal(1,"Display buffer test timed out"); end
endmodule : display_buffer_tb_top
