module stall_tb_top;

    timeunit 1ns; 
    timeprecision 1ps;
    
    import uvm_pkg::*;
    import stall_tb_pkg::*;

    bit clk;
    always #10ns clk = ~clk;

    stalling_unit_if stall_if0 (clk);
    stalling_unit dut0 (stall_if0.DUT);

    initial begin
        stall_if0.Instr_F = 32'd0;
        stall_if0.Instr_D = 32'd0;

        uvm_config_db#(virtual stalling_unit_if.TEST)::set(null, "uvm_test_top.m_top_env.m_agent.m_driver", "vif", stall_if0);

        uvm_config_db#(virtual stalling_unit_if.MONITOR)::set(null, "uvm_test_top.m_top_env.m_agent.m_monitor", "vif", stall_if0);

        run_test("stall_test");
    end

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars;
    end

endmodule : stall_tb_top