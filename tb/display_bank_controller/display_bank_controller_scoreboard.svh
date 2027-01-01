class display_bank_controller_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(display_bank_controller_scoreboard)
    uvm_analysis_imp #(display_bank_controller_item,display_bank_controller_scoreboard) ap_imp;
    int initial_tokens=0,expected_row=0;
    bit have_bank=0,displaying=0,return_pending=0,fault=0,started=0;
    bit saved_bank=0,previous_read=0,previous_reset=0;
    int unsigned check_count=0,mismatch_count=0,read_count=0,row_count=0;
    int unsigned frame_wraps=0,fault_count=0,reset_samples=0,free_waits=0,same_edge_rows=0;
    bit bank_seen[2];
    function new(string name,uvm_component parent);
        super.new(name,parent);
    endfunction : new
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_imp=new("ap_imp",this);
    endfunction : build_phase
    function void check_result(bit passed,string message);
        if(!passed) begin
            mismatch_count++;
            `uvm_error("BANK_MISMATCH",$sformatf("Check %0d: %s",check_count,message))
        end
    endfunction : check_result
    virtual function void write(display_bank_controller_item tr);
        bit exp_free,exp_ready,exp_read,exp_bank,old_fault;
        if(!tr.reset_n) begin
            reset_samples++;
            check_result({tr.row_ready,tr.free_valid,tr.read_enable,tr.underflow}===4'b0,"Outputs active during reset");
            if(previous_reset) check_result(tr.pixel_data_valid===0,"Pixel validity did not reset");
            initial_tokens=0;expected_row=0;have_bank=0;displaying=0;
            return_pending=0;fault=0;started=0;saved_bank=0;previous_read=0;previous_reset=1;
            return;
        end
        previous_reset=0;check_count++;
        exp_free=(initial_tokens<2)||return_pending;
        exp_bank=(initial_tokens<2)?bit'(initial_tokens):saved_bank;
        exp_ready=initial_tokens==2 && !have_bank && !return_pending && !fault;
        exp_read=displaying && !fault && tr.cell_read_enable;
        check_result(tr.free_valid===exp_free,"Free-bank valid incorrect");
        if(exp_free) begin
            check_result(tr.free_bank===exp_bank,"Wrong free bank or bank changed under backpressure");
            if(!tr.free_ready) free_waits++;
        end
        check_result(tr.row_ready===exp_ready,"Completed-row ready incorrect");
        check_result(tr.read_enable===exp_read,"BRAM read enable incorrect");
        check_result(tr.read_column===tr.cell_column,"BRAM read column incorrect");
        if(exp_read) begin
            check_result(tr.read_bank===saved_bank,"BRAM read bank incorrect");
            read_count++;bank_seen[saved_bank]=1;
        end
        check_result(tr.pixel_data_valid===previous_read,"Pixel data validity is not delayed by one clock");
        check_result(tr.underflow===fault,"Sticky underflow incorrect");
        previous_read=exp_read;

        // Independent ownership model; no DUT state is inspected.
        old_fault=fault;
        if(initial_tokens<2) begin
            if(tr.free_ready) initial_tokens++;
        end else if(return_pending) begin
            if(tr.row_prepare) fault=1;
            if(tr.free_ready) begin
                return_pending=0;have_bank=0;
                if(!fault) begin
                    row_count++;
                    if(expected_row==BANK_NY-1) begin expected_row=0;frame_wraps++;end
                    else expected_row++;
                end
            end
        end else if(!fault) begin
            if(displaying) begin
                if(tr.row_prepare) begin displaying=0;fault=1;end
                else if(tr.row_done) begin displaying=0;return_pending=1;end
            end else if(have_bank) begin
                if(tr.row_prepare) begin
                    if(int'(tr.prepare_row)==expected_row) begin displaying=1;started=1;end
                    else if(started) fault=1;
                end
            end else if(tr.row_valid) begin
                if(int'(tr.row_number)!=expected_row) fault=1;
                else begin
                    have_bank=1;saved_bank=tr.row_bank;
                    if(tr.row_prepare && int'(tr.prepare_row)==expected_row) begin
                        displaying=1;started=1;same_edge_rows++;
                    end else if(tr.row_prepare && started) fault=1;
                end
            end else if(started && tr.row_prepare) fault=1;
        end
        if(!old_fault && fault) fault_count++;
    endfunction : write
    virtual function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        check_result(initial_tokens==2 && !have_bank && !return_pending && !fault,"Test ended with outstanding ownership or fault");
        check_result(row_count>=2*BANK_NY && frame_wraps>=2,"Row/frame wrapping not exercised");
        check_result(bank_seen[0] && bank_seen[1] && free_waits>0 && same_edge_rows>0,"Bank selection, backpressure or same-edge arrival not exercised");
        check_result(fault_count>=5 && reset_samples>0 && read_count>0,"Underflow/reset recovery not exercised");
        `uvm_info("BANK_CONTROLLER_SUMMARY",$sformatf("Checks: %0d, mismatches: %0d",check_count,mismatch_count),UVM_LOW)
        `uvm_info("BANK_CONTROLLER_ACTIVITY",
            $sformatf("Completed rows: %0d, frame wraps: %0d, pixel reads: %0d, same-edge rows: %0d, free-bank wait cycles: %0d, expected faults: %0d, reset samples: %0d",
            row_count,frame_wraps,read_count,same_edge_rows,free_waits,fault_count,reset_samples),UVM_LOW)
    endfunction : report_phase
endclass : display_bank_controller_scoreboard
