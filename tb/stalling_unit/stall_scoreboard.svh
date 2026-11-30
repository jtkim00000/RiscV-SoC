class stall_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(stall_scoreboard)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    uvm_analysis_imp #(stall_item, stall_scoreboard) ap_imp;

    logic expected_data;
    bit need_rs1;
    bit need_rs2;
    int unsigned check_count;
    int unsigned mismatch_count;

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_imp = new("ap_imp", this);
    endfunction : build_phase

    virtual function void write(stall_item tr);
        ++check_count;

        need_rs1 = (tr.Instr_F[6:0] == 7'b0110011 || tr.Instr_F[6:0] == 7'b0010011 || tr.Instr_F[6:0] == 7'b0000011 || tr.Instr_F[6:0] == 7'b0100011 || tr.Instr_F[6:0] == 7'b1100011 || tr.Instr_F[6:0] == 7'b1100111 || tr.Instr_F[6:0] == 7'b1110011);
        need_rs2 = (tr.Instr_F[6:0] == 7'b0110011 || tr.Instr_F[6:0] == 7'b0100011 || tr.Instr_F[6:0] == 7'b1100011);

        if(tr.Instr_D[6:0] == 7'b0000011 && tr.Instr_D[11:7] != 5'd0 && ((tr.Instr_D[11:7] == tr.Instr_F[19:15] && need_rs1) || (tr.Instr_D[11:7] == tr.Instr_F[24:20] && need_rs2)))
            expected_data = 1'b1;
        else
            expected_data = 1'b0;

        if(tr.Instr_MUX !== expected_data) begin
            ++mismatch_count;
            `uvm_error("STALL MISMATCH", $sformatf("Expected s=%08h, got %08h", expected_data, tr.Instr_MUX))
        end
    endfunction : write

    virtual function void report_phase(uvm_phase phase);
        super.report_phase(phase);

        `uvm_info(
            "STALL_SUMMARY", 
            $sformatf("Checks: %0d, mismatches: %0d",check_count, mismatch_count),
            UVM_LOW
            )

        if (check_count == 0)
            `uvm_error("STALL_NO_CHECKS", "No Stalling Unit results were checked")
    endfunction : report_phase

endclass : stall_scoreboard