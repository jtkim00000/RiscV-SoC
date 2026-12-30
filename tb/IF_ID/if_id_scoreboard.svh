class if_id_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(if_id_scoreboard)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    uvm_analysis_imp #(if_id_item, if_id_scoreboard) ap_imp;

    logic [31:0] expected_Instr_D;
    logic [31:0] expected_PC_D;
    logic [31:0] expected_PC_Plus_4_D;
    bit          expected_valid = 0;
    int unsigned check_count = 0;
    int unsigned mismatch_count = 0;

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_imp = new("ap_imp", this);
    endfunction : build_phase

    virtual function void write(if_id_item tr);
        if (expected_valid) begin
            ++check_count;

            if (tr.Instr_D !== expected_Instr_D) begin
                ++mismatch_count;
                `uvm_error("IF_ID_MISMATCH", $sformatf("Expected Instr_D=%08h, got %08h", expected_Instr_D, tr.Instr_D))
            end

            if (tr.PC_D !== expected_PC_D) begin
                ++mismatch_count;
                `uvm_error("IF_ID_MISMATCH", $sformatf("Expected PC_D=%08h, got %08h", expected_PC_D, tr.PC_D))
            end

            if (tr.PC_Plus_4_D !== expected_PC_Plus_4_D) begin
                ++mismatch_count;
                `uvm_error("IF_ID_MISMATCH", $sformatf("Expected PC_Plus_4_D=%08h, got %08h", expected_PC_Plus_4_D, tr.PC_Plus_4_D))
            end
        end

        if (tr.FLUSH_E || tr.enable) begin
            expected_Instr_D = tr.FLUSH_E ? 32'd0 : tr.Instr_F;
            expected_PC_D = tr.FLUSH_E ? 32'd0 : tr.PC_F;
            expected_PC_Plus_4_D = tr.FLUSH_E ? 32'd0 : tr.PC_Plus_4_F;
            expected_valid = 1;
        end
    endfunction : write

    virtual function void report_phase(uvm_phase phase);
        super.report_phase(phase);

        `uvm_info(
            "IF_ID_SUMMARY", 
            $sformatf("Checks: %0d, mismatches: %0d",check_count, mismatch_count),
            UVM_LOW
            )

        if (check_count == 0)
            `uvm_error("IF_ID_NO_CHECKS", "No IF_ID results were checked")
    endfunction : report_phase

endclass : if_id_scoreboard