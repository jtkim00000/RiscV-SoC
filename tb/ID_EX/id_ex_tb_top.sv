module id_ex_tb_top;
    timeunit 1ns; 
    timeprecision 1ps;
    
    import uvm_pkg::*;
    import id_ex_tb_pkg::*;

    bit clk;
    always #10ns clk = ~clk;

    id_ex_if id_ex_if0 (clk);
    id_ex dut0 (id_ex_if0.DUT);

    initial begin
        id_ex_if0.enable = 1'b1;
        id_ex_if0.FLUSH_E = 1;
        id_ex_if0.PC_D = 0;
        id_ex_if0.Instr_D = 0;
        id_ex_if0.Imm_D = 0;
        id_ex_if0.RS1_D = 0;
        id_ex_if0.RS2_D = 0;
        id_ex_if0.PC_Plus_4_D = 0;
        id_ex_if0.REG_MUX_D = 0;
        id_ex_if0.REG_EN_D = 0;
        id_ex_if0.WE_D = 0;
        id_ex_if0.SZ_D = 0;
        id_ex_if0.NUM_BYTES_D = 0;
        id_ex_if0.JUMP_D = 0;
        id_ex_if0.JALR_D = 0;
        id_ex_if0.ALU_SEL_D = 0;
        id_ex_if0.ALUMUX1_D = 0;
        id_ex_if0.ALUMUX2_D = 0;
        id_ex_if0.BR_EN_D = 0;
        id_ex_if0.MUL_SEL_D = 0;

        uvm_config_db#(virtual id_ex_if.TEST)::set(null, "uvm_test_top.m_top_env.m_agent.m_driver", "vif", id_ex_if0);

        uvm_config_db#(virtual id_ex_if.MONITOR)::set(null, "uvm_test_top.m_top_env.m_agent.m_monitor", "vif", id_ex_if0);

        run_test("id_ex_test");
    end

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars;
    end

endmodule : id_ex_tb_top