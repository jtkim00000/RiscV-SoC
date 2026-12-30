class ex_mem_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(ex_mem_scoreboard)

    uvm_analysis_imp #(ex_mem_item, ex_mem_scoreboard) ap_imp;
    bit expected_valid = 0;
    int unsigned check_count = 0;
    int unsigned mismatch_count = 0;
    logic [31:0] expected_Instr_M;
    logic [31:0] expected_Imm_M;
    logic [31:0] expected_ALU_M;
    logic [31:0] expected_MUL_M;
    logic [31:0] expected_RS2_M;
    logic [31:0] expected_PC_Plus_4_M;
    logic [1:0] expected_REG_MUX_M;
    logic expected_REG_EN_M;
    logic expected_WE_M;
    logic expected_SZ_M;
    logic [1:0] expected_NUM_BYTES_M;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_imp = new("ap_imp", this);
    endfunction : build_phase

    virtual function void write(ex_mem_item tr);
        // #1step monitor inputs describe the state before this edge.
        // Compare last edge's prediction, then predict this edge's update.
        if (expected_valid) begin
            ++check_count;
            if (tr.Instr_M !== expected_Instr_M) begin
                ++mismatch_count;
                `uvm_error("EX_MEM_MISMATCH",
                    $sformatf("Expected Instr_M=%h, got %h", expected_Instr_M, tr.Instr_M))
            end
            if (tr.Imm_M !== expected_Imm_M) begin
                ++mismatch_count;
                `uvm_error("EX_MEM_MISMATCH",
                    $sformatf("Expected Imm_M=%h, got %h", expected_Imm_M, tr.Imm_M))
            end
            if (tr.ALU_M !== expected_ALU_M) begin
                ++mismatch_count;
                `uvm_error("EX_MEM_MISMATCH",
                    $sformatf("Expected ALU_M=%h, got %h", expected_ALU_M, tr.ALU_M))
            end
            if (tr.MUL_M !== expected_MUL_M) begin
                ++mismatch_count;
                `uvm_error("EX_MEM_MISMATCH",
                    $sformatf("Expected MUL_M=%h, got %h", expected_MUL_M, tr.MUL_M))
            end
            if (tr.RS2_M !== expected_RS2_M) begin
                ++mismatch_count;
                `uvm_error("EX_MEM_MISMATCH",
                    $sformatf("Expected RS2_M=%h, got %h", expected_RS2_M, tr.RS2_M))
            end
            if (tr.PC_Plus_4_M !== expected_PC_Plus_4_M) begin
                ++mismatch_count;
                `uvm_error("EX_MEM_MISMATCH",
                    $sformatf("Expected PC_Plus_4_M=%h, got %h", expected_PC_Plus_4_M, tr.PC_Plus_4_M))
            end
            if (tr.REG_MUX_M !== expected_REG_MUX_M) begin
                ++mismatch_count;
                `uvm_error("EX_MEM_MISMATCH",
                    $sformatf("Expected REG_MUX_M=%h, got %h", expected_REG_MUX_M, tr.REG_MUX_M))
            end
            if (tr.REG_EN_M !== expected_REG_EN_M) begin
                ++mismatch_count;
                `uvm_error("EX_MEM_MISMATCH",
                    $sformatf("Expected REG_EN_M=%h, got %h", expected_REG_EN_M, tr.REG_EN_M))
            end
            if (tr.WE_M !== expected_WE_M) begin
                ++mismatch_count;
                `uvm_error("EX_MEM_MISMATCH",
                    $sformatf("Expected WE_M=%h, got %h", expected_WE_M, tr.WE_M))
            end
            if (tr.SZ_M !== expected_SZ_M) begin
                ++mismatch_count;
                `uvm_error("EX_MEM_MISMATCH",
                    $sformatf("Expected SZ_M=%h, got %h", expected_SZ_M, tr.SZ_M))
            end
            if (tr.NUM_BYTES_M !== expected_NUM_BYTES_M) begin
                ++mismatch_count;
                `uvm_error("EX_MEM_MISMATCH",
                    $sformatf("Expected NUM_BYTES_M=%h, got %h", expected_NUM_BYTES_M, tr.NUM_BYTES_M))
            end
        end

        if (tr.enable) begin
            expected_Instr_M = tr.Instr_E;
            expected_Imm_M = tr.Imm_E;
            expected_ALU_M = tr.ALU_E;
            expected_MUL_M = tr.MUL_E;
            expected_RS2_M = tr.RS2_E;
            expected_PC_Plus_4_M = tr.PC_Plus_4_E;
            expected_REG_MUX_M = tr.REG_MUX_E;
            expected_REG_EN_M = tr.REG_EN_E;
            expected_WE_M = tr.WE_E;
            expected_SZ_M = tr.SZ_E;
            expected_NUM_BYTES_M = tr.NUM_BYTES_E;
            expected_valid = 1;
        end
    endfunction : write

    virtual function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("EX_MEM_SUMMARY",
            $sformatf("Checks: %0d, mismatches: %0d", check_count, mismatch_count), UVM_LOW)
        if (check_count == 0)
            `uvm_error("EX_MEM_NO_CHECKS", "No EX_MEM results were checked")
    endfunction : report_phase

endclass : ex_mem_scoreboard
