class id_ex_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(id_ex_scoreboard)

    uvm_analysis_imp #(id_ex_item, id_ex_scoreboard) ap_imp;
    bit expected_valid = 0;
    int unsigned check_count = 0;
    int unsigned mismatch_count = 0;
    logic [31:0] expected_PC_E;
    logic [31:0] expected_Instr_E;
    logic [31:0] expected_Imm_E;
    logic [31:0] expected_RS1_E;
    logic [31:0] expected_RS2_E;
    logic [31:0] expected_PC_Plus_4_E;
    logic [2:0] expected_REG_MUX_E;
    logic expected_REG_EN_E;
    logic expected_WE_E;
    logic expected_SZ_E;
    logic [1:0] expected_NUM_BYTES_E;
    logic expected_JUMP_E;
    logic expected_JALR_E;
    logic [3:0] expected_ALU_SEL_E;
    logic expected_ALUMUX1_E;
    logic expected_ALUMUX2_E;
    logic expected_BR_EN_E;
    logic [2:0] expected_MUL_SEL_E;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_imp = new("ap_imp", this);
    endfunction : build_phase

    virtual function void write(id_ex_item tr);
        // #1step monitor inputs describe the state before this edge.
        // Compare last edge's prediction, then predict this edge's update.
        if (expected_valid) begin
            ++check_count;
            if (tr.PC_E !== expected_PC_E) begin
                ++mismatch_count;
                `uvm_error("ID_EX_MISMATCH",
                    $sformatf("Expected PC_E=%h, got %h", expected_PC_E, tr.PC_E))
            end
            if (tr.Instr_E !== expected_Instr_E) begin
                ++mismatch_count;
                `uvm_error("ID_EX_MISMATCH",
                    $sformatf("Expected Instr_E=%h, got %h", expected_Instr_E, tr.Instr_E))
            end
            if (tr.Imm_E !== expected_Imm_E) begin
                ++mismatch_count;
                `uvm_error("ID_EX_MISMATCH",
                    $sformatf("Expected Imm_E=%h, got %h", expected_Imm_E, tr.Imm_E))
            end
            if (tr.RS1_E !== expected_RS1_E) begin
                ++mismatch_count;
                `uvm_error("ID_EX_MISMATCH",
                    $sformatf("Expected RS1_E=%h, got %h", expected_RS1_E, tr.RS1_E))
            end
            if (tr.RS2_E !== expected_RS2_E) begin
                ++mismatch_count;
                `uvm_error("ID_EX_MISMATCH",
                    $sformatf("Expected RS2_E=%h, got %h", expected_RS2_E, tr.RS2_E))
            end
            if (tr.PC_Plus_4_E !== expected_PC_Plus_4_E) begin
                ++mismatch_count;
                `uvm_error("ID_EX_MISMATCH",
                    $sformatf("Expected PC_Plus_4_E=%h, got %h", expected_PC_Plus_4_E, tr.PC_Plus_4_E))
            end
            if (tr.REG_MUX_E !== expected_REG_MUX_E) begin
                ++mismatch_count;
                `uvm_error("ID_EX_MISMATCH",
                    $sformatf("Expected REG_MUX_E=%h, got %h", expected_REG_MUX_E, tr.REG_MUX_E))
            end
            if (tr.REG_EN_E !== expected_REG_EN_E) begin
                ++mismatch_count;
                `uvm_error("ID_EX_MISMATCH",
                    $sformatf("Expected REG_EN_E=%h, got %h", expected_REG_EN_E, tr.REG_EN_E))
            end
            if (tr.WE_E !== expected_WE_E) begin
                ++mismatch_count;
                `uvm_error("ID_EX_MISMATCH",
                    $sformatf("Expected WE_E=%h, got %h", expected_WE_E, tr.WE_E))
            end
            if (tr.SZ_E !== expected_SZ_E) begin
                ++mismatch_count;
                `uvm_error("ID_EX_MISMATCH",
                    $sformatf("Expected SZ_E=%h, got %h", expected_SZ_E, tr.SZ_E))
            end
            if (tr.NUM_BYTES_E !== expected_NUM_BYTES_E) begin
                ++mismatch_count;
                `uvm_error("ID_EX_MISMATCH",
                    $sformatf("Expected NUM_BYTES_E=%h, got %h", expected_NUM_BYTES_E, tr.NUM_BYTES_E))
            end
            if (tr.JUMP_E !== expected_JUMP_E) begin
                ++mismatch_count;
                `uvm_error("ID_EX_MISMATCH",
                    $sformatf("Expected JUMP_E=%h, got %h", expected_JUMP_E, tr.JUMP_E))
            end
            if (tr.JALR_E !== expected_JALR_E) begin
                ++mismatch_count;
                `uvm_error("ID_EX_MISMATCH",
                    $sformatf("Expected JALR_E=%h, got %h", expected_JALR_E, tr.JALR_E))
            end
            if (tr.ALU_SEL_E !== expected_ALU_SEL_E) begin
                ++mismatch_count;
                `uvm_error("ID_EX_MISMATCH",
                    $sformatf("Expected ALU_SEL_E=%h, got %h", expected_ALU_SEL_E, tr.ALU_SEL_E))
            end
            if (tr.ALUMUX1_E !== expected_ALUMUX1_E) begin
                ++mismatch_count;
                `uvm_error("ID_EX_MISMATCH",
                    $sformatf("Expected ALUMUX1_E=%h, got %h", expected_ALUMUX1_E, tr.ALUMUX1_E))
            end
            if (tr.ALUMUX2_E !== expected_ALUMUX2_E) begin
                ++mismatch_count;
                `uvm_error("ID_EX_MISMATCH",
                    $sformatf("Expected ALUMUX2_E=%h, got %h", expected_ALUMUX2_E, tr.ALUMUX2_E))
            end
            if (tr.BR_EN_E !== expected_BR_EN_E) begin
                ++mismatch_count;
                `uvm_error("ID_EX_MISMATCH",
                    $sformatf("Expected BR_EN_E=%h, got %h", expected_BR_EN_E, tr.BR_EN_E))
            end
            if (tr.MUL_SEL_E !== expected_MUL_SEL_E) begin
                ++mismatch_count;
                `uvm_error("ID_EX_MISMATCH",
                    $sformatf("Expected MUL_SEL_E=%h, got %h", expected_MUL_SEL_E, tr.MUL_SEL_E))
            end
        end

        if (tr.FLUSH_E || tr.enable) begin
            expected_PC_E = tr.FLUSH_E ? '0 : tr.PC_D;
            expected_Instr_E = tr.FLUSH_E ? '0 : tr.Instr_D;
            expected_Imm_E = tr.FLUSH_E ? '0 : tr.Imm_D;
            expected_RS1_E = tr.FLUSH_E ? '0 : tr.RS1_D;
            expected_RS2_E = tr.FLUSH_E ? '0 : tr.RS2_D;
            expected_PC_Plus_4_E = tr.FLUSH_E ? '0 : tr.PC_Plus_4_D;
            expected_REG_MUX_E = tr.FLUSH_E ? '0 : tr.REG_MUX_D;
            expected_REG_EN_E = tr.FLUSH_E ? '0 : tr.REG_EN_D;
            expected_WE_E = tr.FLUSH_E ? '0 : tr.WE_D;
            expected_SZ_E = tr.FLUSH_E ? '0 : tr.SZ_D;
            expected_NUM_BYTES_E = tr.FLUSH_E ? '0 : tr.NUM_BYTES_D;
            expected_JUMP_E = tr.FLUSH_E ? '0 : tr.JUMP_D;
            expected_JALR_E = tr.FLUSH_E ? '0 : tr.JALR_D;
            expected_ALU_SEL_E = tr.FLUSH_E ? '0 : tr.ALU_SEL_D;
            expected_ALUMUX1_E = tr.FLUSH_E ? '0 : tr.ALUMUX1_D;
            expected_ALUMUX2_E = tr.FLUSH_E ? '0 : tr.ALUMUX2_D;
            expected_BR_EN_E = tr.FLUSH_E ? '0 : tr.BR_EN_D;
            expected_MUL_SEL_E = tr.FLUSH_E ? '0 : tr.MUL_SEL_D;
            expected_valid = 1;
        end
    endfunction : write

    virtual function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("ID_EX_SUMMARY",
            $sformatf("Checks: %0d, mismatches: %0d", check_count, mismatch_count), UVM_LOW)
        if (check_count == 0)
            `uvm_error("ID_EX_NO_CHECKS", "No ID_EX results were checked")
    endfunction : report_phase

endclass : id_ex_scoreboard
