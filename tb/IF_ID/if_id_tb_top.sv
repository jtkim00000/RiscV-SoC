module if_id_tb_top;
    timeunit 1ns; 
    timeprecision 1ps;
    
    import uvm_pkg::*;
    import if_id_tb_pkg::*;

    bit clk;
    always #10ns clk = ~clk;

    if_id_if if_id_if0 (clk);
    if_id dut0 (if_id_if0.DUT);

    initial begin
        if_id_if0.enable = 1'b1;
        if_id_if0.FLUSH_E     = 1'b1;
        if_id_if0.Instr_F = 32'd0;
        if_id_if0.PC_F = 32'd0;
        if_id_if0.PC_Plus_4_F = 32'd0;

        uvm_config_db#(virtual if_id_if.TEST)::set(null, "uvm_test_top.m_top_env.m_agent.m_driver", "vif", if_id_if0);

        uvm_config_db#(virtual if_id_if.MONITOR)::set(null, "uvm_test_top.m_top_env.m_agent.m_monitor", "vif", if_id_if0);

        run_test("if_id_test");
    end

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars;
    end

endmodule : if_id_tb_top