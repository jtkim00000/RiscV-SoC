class display_buffer_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(display_buffer_scoreboard)
    uvm_analysis_imp #(display_buffer_item, display_buffer_scoreboard) ap_imp;
    logic [31:0] reference_memory [0:2*BUFFER_NX-1];
    bit written [0:2*BUFFER_NX-1];
    bit read_seen [0:2*BUFFER_NX-1];
    logic [31:0] expected_data='x;
    bit expected_known=0;
    int unsigned check_count=0, mismatch_count=0, known_checks=0;
    int unsigned write_count=0, read_count=0, hold_count=0;

    function new(string name, uvm_component parent);
        super.new(name,parent);
    endfunction : new
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_imp=new("ap_imp",this);
    endfunction : build_phase
    virtual function void write(display_buffer_item tr);
        int index;
        if (!tr.read_sample) begin
            if (tr.write_enable) begin
                index=int'(tr.write_bank)*BUFFER_NX+int'(tr.write_column);
                reference_memory[index]=tr.write_data;
                written[index]=1;
                write_count++;
            end
        end else begin
            // #1step observes the result of the PREVIOUS pixel-clock edge.
            // Compare first, then model the read taking place at this edge.
            check_count++;
            if (expected_known) known_checks++;
            if (tr.read_data !== expected_data) begin
                mismatch_count++;
                `uvm_error("BUFFER_MISMATCH",
                    $sformatf("Expected read_data=%08h, got %08h",expected_data,tr.read_data))
            end
            if (tr.read_enable) begin
                index=int'(tr.read_bank)*BUFFER_NX+int'(tr.read_column);
                expected_data=reference_memory[index];
                expected_known=written[index];
                read_seen[index]=1;
                read_count++;
            end else begin
                // A disabled read holds the last output, even if RAM is written.
                hold_count++;
            end
        end
    endfunction : write
    virtual function void report_phase(uvm_phase phase);
        bit complete=1;
        super.report_phase(phase);
        foreach(written[i]) if(!written[i] || !read_seen[i]) complete=0;
        if (!complete || known_checks<2*BUFFER_NX || !hold_count) begin
            mismatch_count++;
            `uvm_error("BUFFER_ACTIVITY","Both banks must be filled/read and output hold must be exercised")
        end
        `uvm_info("DISPLAY_BUFFER_SUMMARY",
            $sformatf("Checks: %0d, mismatches: %0d",check_count,mismatch_count),UVM_LOW)
        `uvm_info("DISPLAY_BUFFER_ACTIVITY",
            $sformatf("Writes: %0d, reads: %0d, hold cycles: %0d, known-data checks: %0d; all %0d bank/column locations written and read: %b",
                      write_count,read_count,hold_count,known_checks,2*BUFFER_NX,complete),UVM_LOW)
        if (!check_count) `uvm_error("BUFFER_NO_CHECKS","No display buffer results were checked")
    endfunction : report_phase
endclass : display_buffer_scoreboard
