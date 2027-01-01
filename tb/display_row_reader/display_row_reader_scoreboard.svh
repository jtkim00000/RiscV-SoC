class display_row_reader_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(display_row_reader_scoreboard)
    uvm_analysis_imp #(display_row_reader_item,display_row_reader_scoreboard) ap_imp;
    bit bank_active=0,pending_request=0,response_available=0,expect_error=0;
    bit saved_bank,high_half=0,request_stalled=0,publish_stalled=0;
    logic[31:0] frame_base;
    logic[63:0] response_data;
    logic[23:0] held_address;
    int expected_row=0,writes_in_row=0;
    int unsigned check_count=0,mismatch_count=0,request_count=0,write_count=0;
    int unsigned row_count=0,frame_wraps=0,error_count=0,reset_samples=0;
    int unsigned request_waits=0,publish_waits=0,ignored_base_changes=0;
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
            `uvm_error("ROW_MISMATCH",message)
        end
    endfunction : check_result
    virtual function void write(display_row_reader_item tr);
        logic[23:0] expected_address;
        logic[31:0] expected_data;
        if(!tr.reset_n) begin
            reset_samples++;
            bank_active=0; pending_request=0; response_available=0; expect_error=0;
            request_stalled=0; publish_stalled=0; high_half=0;
            expected_row=0; writes_in_row=0; frame_base=0;
            check_result({tr.req_valid,tr.rsp_ready,tr.write_enable,tr.free_ready,tr.row_valid,tr.error}===6'b0,
                         "Outputs active during reset");
            return;
        end
        check_result(tr.req_write===0 && tr.req_wdata===64'd0 && tr.req_wstrb===8'd0,"Display client must issue reads only");
        if(expect_error) begin
            check_result(tr.error===1,"DDR response error must stay latched until reset");
            check_result({tr.req_valid,tr.rsp_ready,tr.write_enable,tr.free_ready,tr.row_valid}===5'b0,
                         "Reader continued after a failed DDR response");
            return;
        end
        check_result(tr.error===0,"Unexpected reader error");
        if(!tr.init_calib_complete) check_result(tr.free_ready===0,"Bank accepted before calibration");
        if(request_stalled)
            check_result(tr.req_valid===1 && tr.req_word_addr===held_address,"Stalled DDR request changed");
        request_stalled=tr.req_valid && !tr.req_ready;
        held_address=tr.req_word_addr;
        if(request_stalled) request_waits++;
        if(publish_stalled) check_result(tr.row_valid===1,"Completed-row valid withdrawn under backpressure");
        publish_stalled=tr.row_valid && !tr.row_ready;
        if(publish_stalled) publish_waits++;

        if(tr.free_valid && tr.free_ready) begin
            check_result(!bank_active && !pending_request && !response_available,"Bank acquired before previous row finished");
            bank_active=1; saved_bank=tr.free_bank; bank_seen[tr.free_bank]=1;
            writes_in_row=0; high_half=0;
            if(expected_row==0) frame_base=tr.framebuffer_base;
            else if(tr.framebuffer_base!=frame_base) ignored_base_changes++;
        end
        if(tr.req_valid && tr.req_ready) begin
            check_count++; request_count++;
            check_result(bank_active && !pending_request && !response_available,"Unexpected or overlapping DDR request");
            expected_address=(frame_base>>3)+expected_row*(READER_NX/2)+(writes_in_row/2);
            check_result(tr.req_word_addr===expected_address,
                $sformatf("Row %0d column %0d: expected word address %h got %h",expected_row,writes_in_row,expected_address,tr.req_word_addr));
            pending_request=1;
        end
        if(tr.rsp_valid && tr.rsp_ready) begin
            check_result(pending_request && !response_available,"Response accepted without a pending request");
            pending_request=0;
            if(tr.rsp_error) begin expect_error=1; error_count++; end
            else begin response_data=tr.rsp_rdata; response_available=1; high_half=0; end
        end
        if(tr.write_enable) begin
            check_count++; write_count++;
            check_result(bank_active && response_available && !pending_request && !expect_error,"BRAM write without successful response");
            check_result(tr.write_bank===saved_bank,"BRAM write bank changed");
            check_result(int'(tr.write_column)==writes_in_row && writes_in_row<READER_NX,"BRAM column incorrect or row overrun");
            expected_data=high_half ? response_data[63:32] : response_data[31:0];
            check_result(tr.write_data===expected_data,
                $sformatf("Row %0d column %0d: expected data %h got %h",expected_row,writes_in_row,expected_data,tr.write_data));
            writes_in_row++;
            if(high_half) response_available=0;
            high_half=!high_half;
        end
        if(tr.row_valid) begin
            check_result(bank_active && writes_in_row==READER_NX && !pending_request && !response_available && !expect_error,
                         "Incomplete or failed row published");
            check_result(tr.row_bank===saved_bank && int'(tr.row_number)==expected_row,"Published bank or row number incorrect");
            if(tr.row_ready) begin
                check_count++; row_count++; bank_active=0;
                if(expected_row==READER_NY-1) begin expected_row=0; frame_wraps++; end
                else expected_row++;
            end
        end
    endfunction : write
    virtual function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        check_result(!bank_active && !pending_request && !response_available && !expect_error,"Test ended with unfinished work");
        check_result(row_count>=2*READER_NY && frame_wraps>=2,"Frame wrapping not exercised");
        check_result(error_count>0 && reset_samples>0,"Error/reset recovery not exercised");
        check_result(bank_seen[0] && bank_seen[1] && request_waits>0 && publish_waits>0 && ignored_base_changes>0,
                     "Bank selection, backpressure or frame-base retention not exercised");
        `uvm_info("ROW_READER_SUMMARY",$sformatf("Checks: %0d, mismatches: %0d",check_count,mismatch_count),UVM_LOW)
        `uvm_info("ROW_READER_ACTIVITY",
            $sformatf("Requests: %0d, BRAM writes: %0d, completed rows: %0d, frame wraps: %0d, expected DDR errors: %0d, reset samples: %0d, request/publish wait cycles: %0d/%0d, mid-frame base changes ignored: %0d",
            request_count,write_count,row_count,frame_wraps,error_count,reset_samples,request_waits,publish_waits,ignored_base_changes),UVM_LOW)
    endfunction : report_phase
endclass : display_row_reader_scoreboard
