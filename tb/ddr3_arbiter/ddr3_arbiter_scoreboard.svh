class ddr3_arbiter_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(ddr3_arbiter_scoreboard)
    uvm_analysis_imp #(ddr3_arbiter_item,ddr3_arbiter_scoreboard) ap_imp;
    // Abstract transaction record; no access to DUT state or internal registers.
    bit pending=0, submitted=0, owner=0, last_owner=1;
    logic [96:0] saved_request;
    int unsigned check_count=0,mismatch_count=0;
    int unsigned accepted[2]='{0,0}, completed[2]='{0,0};
    int unsigned discarded=0, submitted_discards=0, unsent_discards=0;
    int unsigned ties=0, reads=0, writes=0, errors=0, request_waits=0,response_waits=0;
    function new(string name,uvm_component parent);super.new(name,parent);endfunction
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);ap_imp=new("ap_imp",this);
    endfunction
    function void check_result(bit passed,string message);
        check_count++;
        if(!passed) begin mismatch_count++;`uvm_error("ARBITER_MISMATCH",message) end
    endfunction
    function void write(ddr3_arbiter_item tr);
        bit select_display, expect_cpu_ready, expect_display_ready;
        logic [96:0] wrapper_request;
        logic [64:0] cpu_response, display_response, response;
        wrapper_request={tr.req_write,tr.req_word_addr,tr.req_wdata,tr.req_wstrb};
        cpu_response={tr.cpu_rsp_error,tr.cpu_rsp_rdata};
        display_response={tr.display_rsp_error,tr.display_rsp_rdata};
        response=tr.rsp_valid ? {tr.rsp_error,tr.rsp_rdata} : '0;
        if(!tr.reset_n) begin
            check_result({tr.cpu_req_ready,tr.display_req_ready,tr.cpu_rsp_valid,tr.display_rsp_valid,
                tr.req_valid,tr.rsp_ready}==='0,"Handshake active during reset");
            check_result(wrapper_request==='0 && cpu_response==='0 && display_response==='0,"Payload active during reset");
            if(pending) begin
                discarded++;
                if(submitted) submitted_discards++;else unsent_discards++;
            end
            pending=0;submitted=0;last_owner=1;
            return;
        end
        select_display=tr.cpu_req_valid && tr.display_req_valid ? !last_owner : tr.display_req_valid;
        expect_cpu_ready=!pending && (tr.cpu_req_valid || tr.display_req_valid) && !select_display;
        expect_display_ready=!pending && (tr.cpu_req_valid || tr.display_req_valid) && select_display;
        check_result(tr.cpu_req_ready===expect_cpu_ready && tr.display_req_ready===expect_display_ready,
            "Incorrect grant, round-robin priority, or extra outstanding request");
        check_result(tr.req_valid===(pending && !submitted),"Missing or duplicate wrapper request");
        check_result(wrapper_request===(pending && !submitted ? saved_request : 97'd0),"Saved request changed or wrong byte strobes");
        check_result(tr.cpu_rsp_valid===(pending && submitted && !owner && tr.rsp_valid),"Wrong CPU response routing");
        check_result(tr.display_rsp_valid===(pending && submitted && owner && tr.rsp_valid),"Wrong display response routing");
        check_result(cpu_response===(pending && submitted && !owner ? response : 65'd0),"CPU response payload/error mismatch");
        check_result(display_response===(pending && submitted && owner ? response : 65'd0),"Display response payload/error mismatch");
        check_result(tr.rsp_ready===(pending && submitted && (owner ? tr.display_rsp_ready : tr.cpu_rsp_ready)),
            "Response readiness came from the wrong client");
        if(!pending && (tr.cpu_req_valid || tr.display_req_valid)) begin
            owner=select_display;last_owner=owner;pending=1;submitted=0;
            accepted[owner]++;
            if(tr.cpu_req_valid && tr.display_req_valid) ties++;
            saved_request=owner ? {tr.display_req_write,tr.display_req_word_addr,tr.display_req_wdata,tr.display_req_wstrb}
                                : {tr.cpu_req_write,tr.cpu_req_word_addr,tr.cpu_req_wdata,tr.cpu_req_wstrb};
            if(saved_request[96]) writes++;else reads++;
        end
        else if(pending && !submitted) begin
            if(tr.req_valid && tr.req_ready) submitted=1;
            else request_waits++;
        end
        else if(pending && submitted) begin
            if(tr.rsp_valid && tr.rsp_ready) begin
                completed[owner]++;if(tr.rsp_error) errors++;
                pending=0;submitted=0;
            end else response_waits++;
        end
    endfunction
    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        check_result(!pending,"Final drain left an outstanding request");
        check_result(accepted[0]+accepted[1]==completed[0]+completed[1]+discarded,"Transaction accounting mismatch");
        check_result(completed[0]>0 && completed[1]>0 && ties>20 && reads>0 && writes>0 && errors>0,
            "Missing clients, contention, read/write, or error activity");
        check_result(unsent_discards>0 && submitted_discards>0 && request_waits>0 && response_waits>0,
            "Missing reset-in-flight or backpressure activity");
        `uvm_info("ARBITER_SUMMARY",$sformatf("Checks: %0d, mismatches: %0d",check_count,mismatch_count),UVM_LOW)
        `uvm_info("ARBITER_ACTIVITY",$sformatf("CPU completed: %0d, display completed: %0d, ties: %0d, reads/writes: %0d/%0d, error responses: %0d, request/response wait cycles: %0d/%0d, reset discards unsent/submitted: %0d/%0d",completed[0],completed[1],ties,reads,writes,errors,request_waits,response_waits,unsent_discards,submitted_discards),UVM_LOW)
    endfunction
endclass : ddr3_arbiter_scoreboard
