class async_fifo_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(async_fifo_scoreboard)
    uvm_analysis_imp #(async_fifo_item,async_fifo_scoreboard) ap_imp;
    logic [DATA_WIDTH-1:0] queue[$], held_data, ignored;
    bit stalled=0;
    int unsigned depth=2,check_count=0,mismatch_count=0;
    int unsigned writes=0,reads=0,discards=0,full_samples=0,empty_samples=0,reset_samples=0;
    function new(string name,uvm_component parent);super.new(name,parent);endfunction
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);ap_imp=new("ap_imp",this);
        void'(uvm_config_db#(int unsigned)::get(this,"","depth",depth));
    endfunction
    function void check_result(bit passed,string message);
        check_count++;
        if(!passed) begin mismatch_count++; `uvm_error("FIFO_MISMATCH",message) end
    endfunction
    function void write(async_fifo_item tr);
        if(!tr.write_reset_n || !tr.read_reset_n) begin
            reset_samples++; discards+=queue.size();queue.delete();stalled=0;
            if(tr.write_sample) check_result(tr.write_ready===0,"Ready active during reset");
            else check_result(tr.read_valid===0 && tr.read_data==='0,"Output active during reset");
            return;
        end
        if(tr.write_sample) begin
            check_result(!$isunknown(tr.write_ready),"Unknown write_ready");
            if(tr.write_valid && tr.write_ready) begin
                queue.push_back(tr.write_data);writes++;
                check_result(queue.size()<=depth,"FIFO overflow");
            end
            if(queue.size()==depth && !tr.write_ready) full_samples++;
        end else begin
            check_result(!$isunknown(tr.read_valid),"Unknown read_valid");
            if(stalled) check_result(tr.read_valid===1 && tr.read_data===held_data,"Head changed under backpressure");
            stalled=tr.read_valid && !tr.read_ready;held_data=tr.read_data;
            if(tr.read_valid) begin
                check_result(queue.size()>0,"FIFO underflow or stale entry after reset");
                if(queue.size()>0) begin
                    check_result(tr.read_data===queue[0],"Wrong data or ordering");
                    if(tr.read_ready) begin ignored=queue.pop_front();reads++;end
                end
            end else begin
                check_result(tr.read_data==='0,"Invalid data must be masked");
                if(queue.size()==0) empty_samples++;
            end
        end
    endfunction
    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        check_result(queue.size()==0,"Final drain left queued entries");
        check_result(writes==reads+discards,"Accepted transfer accounting mismatch");
        check_result(reads>4*depth && full_samples>0 && empty_samples>0 && discards>0,
            "Missing wraparound/full/empty/reset-discard activity");
        `uvm_info("FIFO_SUMMARY",$sformatf("Checks: %0d, mismatches: %0d",check_count,mismatch_count),UVM_LOW)
        `uvm_info("FIFO_ACTIVITY",$sformatf("Width: %0d, depth: %0d, writes: %0d, reads: %0d, reset discards: %0d, full samples: %0d, empty samples: %0d, reset samples: %0d",DATA_WIDTH,depth,writes,reads,discards,full_samples,empty_samples,reset_samples),UVM_LOW)
    endfunction
endclass
