module forward_tb_top;

    timeunit 1ns; 
    timeprecision 1ps;
    
    import uvm_pkg::*;
    import forward_tb_pkg::*;

    bit clk;
    always #10ns clk = ~clk;

    forwarding_unit_if forward_if0 (clk);
    forwarding_unit dut0 (forward_if0.DUT);

    initial begin
        forward_if0.Instr_E = 32'd0;
        forward_if0.Instr_M = 32'd0;
        forward_if0.Instr_W = 32'd0;
        forward_if0.REG_EN_M = 1'b0;
        forward_if0.REG_EN_W = 1'b0;

        uvm_config_db#(virtual forwarding_unit_if.TEST)::set(null, "uvm_test_top.m_top_env.m_agent.m_driver", "vif", forward_if0);

        uvm_config_db#(virtual forwarding_unit_if.MONITOR)::set(null, "uvm_test_top.m_top_env.m_agent.m_monitor", "vif", forward_if0);

        run_test("forward_test");
    end

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars;
    end

endmodule : forward_tb_top