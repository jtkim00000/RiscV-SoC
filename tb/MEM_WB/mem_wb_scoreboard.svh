class mem_wb_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(mem_wb_scoreboard)

    uvm_analysis_imp #(mem_wb_item, mem_wb_scoreboard) ap_imp;
    bit expected_valid = 0;
    int unsigned check_count = 0;
    int unsigned mismatch_count = 0;
    logic [31:0] expected_Instr_W;
    logic [31:0] expected_Imm_W;
    logic [31:0] expected_ALU_W;
    logic [31:0] expected_MEM_W;
    logic [31:0] expected_MUL_W;
    logic [31:0] expected_PC_Plus_4_W;
    logic [2:0] expected_REG_MUX_W;
    logic expected_REG_EN_W;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_imp = new("ap_imp", this);
    endfunction : build_phase

    virtual function void write(mem_wb_item tr);
        // #1step monitor inputs describe the state before this edge.
        // Compare last edge's prediction, then predict this edge's update.
        if (expected_valid) begin
            ++check_count;
            if (tr.Instr_W !== expected_Instr_W) begin
                ++mismatch_count;
                `uvm_error("MEM_WB_MISMATCH",
                    $sformatf("Expected Instr_W=%h, got %h", expected_Instr_W, tr.Instr_W))
            end
            if (tr.Imm_W !== expected_Imm_W) begin
                ++mismatch_count;
                `uvm_error("MEM_WB_MISMATCH",
                    $sformatf("Expected Imm_W=%h, got %h", expected_Imm_W, tr.Imm_W))
            end
            if (tr.ALU_W !== expected_ALU_W) begin
                ++mismatch_count;
                `uvm_error("MEM_WB_MISMATCH",
                    $sformatf("Expected ALU_W=%h, got %h", expected_ALU_W, tr.ALU_W))
            end
            if (tr.MEM_W !== expected_MEM_W) begin
                ++mismatch_count;
                `uvm_error("MEM_WB_MISMATCH",
                    $sformatf("Expected MEM_W=%h, got %h", expected_MEM_W, tr.MEM_W))
            end
            if (tr.MUL_W !== expected_MUL_W) begin
                ++mismatch_count;
                `uvm_error("MEM_WB_MISMATCH",
                    $sformatf("Expected MUL_W=%h, got %h", expected_MUL_W, tr.MUL_W))
            end
            if (tr.PC_Plus_4_W !== expected_PC_Plus_4_W) begin
                ++mismatch_count;
                `uvm_error("MEM_WB_MISMATCH",
                    $sformatf("Expected PC_Plus_4_W=%h, got %h", expected_PC_Plus_4_W, tr.PC_Plus_4_W))
            end
            if (tr.REG_MUX_W !== expected_REG_MUX_W) begin
                ++mismatch_count;
                `uvm_error("MEM_WB_MISMATCH",
                    $sformatf("Expected REG_MUX_W=%h, got %h", expected_REG_MUX_W, tr.REG_MUX_W))
            end
            if (tr.REG_EN_W !== expected_REG_EN_W) begin
                ++mismatch_count;
                `uvm_error("MEM_WB_MISMATCH",
                    $sformatf("Expected REG_EN_W=%h, got %h", expected_REG_EN_W, tr.REG_EN_W))
            end
        end

        if (tr.enable) begin
            expected_Instr_W = tr.Instr_M;
            expected_Imm_W = tr.Imm_M;
            expected_ALU_W = tr.ALU_M;
            expected_MEM_W = tr.MEM_M;
            expected_MUL_W = tr.MUL_M;
            expected_PC_Plus_4_W = tr.PC_Plus_4_M;
            expected_REG_MUX_W = tr.REG_MUX_M;
            expected_REG_EN_W = tr.REG_EN_M;
            expected_valid = 1;
        end
    endfunction : write

    virtual function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("MEM_WB_SUMMARY",
            $sformatf("Checks: %0d, mismatches: %0d", check_count, mismatch_count), UVM_LOW)
        if (check_count == 0)
            `uvm_error("MEM_WB_NO_CHECKS", "No MEM_WB results were checked")
    endfunction : report_phase

endclass : mem_wb_scoreboard
