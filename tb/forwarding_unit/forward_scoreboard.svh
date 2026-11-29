class forward_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(forward_scoreboard)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    uvm_analysis_imp #(forward_item, forward_scoreboard) ap_imp;

    logic [1:0] expected_RS1_MUX;
    logic [1:0] expected_RS2_MUX;
    bit          expected_valid;
    int unsigned check_count;
    int unsigned mismatch_count;

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_imp = new("ap_imp", this);
    endfunction : build_phase

    // ========================================
    // Scoreboard Helper Functions
    // ========================================

    function automatic logic [1:0] predict_rs1_mux(
        logic [31:0] Instr_E,
        logic [31:0] Instr_M,
        logic [31:0] Instr_W,
        logic REG_EN_M,
        logic REG_EN_W
    );
        if(REG_EN_M && Instr_M[11:7] != 5'd0 && Instr_M[11:7] == Instr_E[19:15])
            return 2'b01; 
        else if (REG_EN_W && Instr_W[11:7] != 5'd0 && Instr_W[11:7] == Instr_E[19:15])
            return 2'b10;
        else
            return 2'b00;
    endfunction

    function automatic logic [1:0] predict_rs2_mux(
        logic [31:0] Instr_E,
        logic [31:0] Instr_M,
        logic [31:0] Instr_W,
        logic REG_EN_M,
        logic REG_EN_W
    );
        if(REG_EN_M && Instr_M[11:7] != 5'd0 && Instr_M[11:7] == Instr_E[24:20])
            return 2'b01; 
        else if (REG_EN_W && Instr_W[11:7] != 5'd0 && Instr_W[11:7] == Instr_E[24:20])
            return 2'b10;
        else
            return 2'b00;
    endfunction

    virtual function void write(forward_item tr);
        ++check_count;

        expected_RS1_MUX = predict_rs1_mux(tr.Instr_E, tr.Instr_M, tr.Instr_W, tr.REG_EN_M, tr.REG_EN_W);
        expected_RS2_MUX = predict_rs2_mux(tr.Instr_E, tr.Instr_M, tr.Instr_W, tr.REG_EN_M, tr.REG_EN_W);

        if(tr.RS1_MUX !== expected_RS1_MUX) begin
            ++mismatch_count;
            `uvm_error("FORWARD MISMATCH", $sformatf("Expected RS1_MUX=%08h, got %08h", expected_RS1_MUX, tr.RS1_MUX))
        end

        if(tr.RS2_MUX !== expected_RS2_MUX) begin
            ++mismatch_count;
            `uvm_error("FORWARD MISMATCH", $sformatf("Expected RS2_MUX=%08h, got %08h", expected_RS2_MUX, tr.RS2_MUX))
        end
    endfunction : write

    virtual function void report_phase(uvm_phase phase);
        super.report_phase(phase);

        `uvm_info(
            "FORWARD_SUMMARY", 
            $sformatf("Checks: %0d, mismatches: %0d",check_count, mismatch_count),
            UVM_LOW
            )

        if (check_count == 0)
            `uvm_error("FORWARD_NO_CHECKS", "No Forwarding Unit results were checked")
    endfunction : report_phase

endclass : forward_scoreboard