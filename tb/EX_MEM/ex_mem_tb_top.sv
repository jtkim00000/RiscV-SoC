module ex_mem_tb_top;
    timeunit 1ns; 
    timeprecision 1ps;
    
    import uvm_pkg::*;
    import ex_mem_tb_pkg::*;

    bit clk;
    always #10ns clk = ~clk;

    ex_mem_if ex_mem_if0 (clk);
    ex_mem dut0 (ex_mem_if0.DUT);

    initial begin
        ex_mem_if0.enable = 1'b1;
        ex_mem_if0.Instr_E = 0;
        ex_mem_if0.Imm_E = 0;
        ex_mem_if0.ALU_E = 0;
        ex_mem_if0.MUL_E = 0;
        ex_mem_if0.RS2_E = 0;
        ex_mem_if0.PC_Plus_4_E = 0;
        ex_mem_if0.REG_MUX_E = 0;
        ex_mem_if0.REG_EN_E = 0;
        ex_mem_if0.WE_E = 0;
        ex_mem_if0.SZ_E = 0;
        ex_mem_if0.NUM_BYTES_E = 0;

        uvm_config_db#(virtual ex_mem_if.TEST)::set(null, "uvm_test_top.m_top_env.m_agent.m_driver", "vif", ex_mem_if0);

        uvm_config_db#(virtual ex_mem_if.MONITOR)::set(null, "uvm_test_top.m_top_env.m_agent.m_monitor", "vif", ex_mem_if0);

        run_test("ex_mem_test");
    end

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars;
    end

endmodule : ex_mem_tb_top