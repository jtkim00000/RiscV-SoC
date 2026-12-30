module mem_wb_tb_top;
    timeunit 1ns; 
    timeprecision 1ps;
    
    import uvm_pkg::*;
    import mem_wb_tb_pkg::*;

    bit clk;
    always #10ns clk = ~clk;

    mem_wb_if mem_wb_if0 (clk);
    mem_wb dut0 (mem_wb_if0.DUT);

    initial begin
        mem_wb_if0.enable = 1'b1;
        mem_wb_if0.Instr_M = 0;
        mem_wb_if0.Imm_M = 0;
        mem_wb_if0.ALU_M = 0;
        mem_wb_if0.MEM_M = 0;
        mem_wb_if0.MUL_M = 0;
        mem_wb_if0.PC_Plus_4_M = 0;
        mem_wb_if0.REG_MUX_M = 0;
        mem_wb_if0.REG_EN_M = 0;

        uvm_config_db#(virtual mem_wb_if.TEST)::set(null, "uvm_test_top.m_top_env.m_agent.m_driver", "vif", mem_wb_if0);

        uvm_config_db#(virtual mem_wb_if.MONITOR)::set(null, "uvm_test_top.m_top_env.m_agent.m_monitor", "vif", mem_wb_if0);

        run_test("mem_wb_test");
    end

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars;
    end

endmodule : mem_wb_tb_top