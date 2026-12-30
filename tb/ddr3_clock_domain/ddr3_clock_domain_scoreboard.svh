class ddr3_clock_domain_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(ddr3_clock_domain_scoreboard)
    uvm_analysis_imp #(ddr3_clock_domain_item, ddr3_clock_domain_scoreboard) ap_imp;

    logic [96:0] request_queue[$];
    logic [64:0] response_queue[$];
    logic [96:0] cpu_held_request, ddr_held_request;
    logic [64:0] ddr_held_response, cpu_held_response;
    bit cpu_request_stalled = 0, ddr_request_stalled = 0;
    bit ddr_response_stalled = 0, cpu_response_stalled = 0;
    int unsigned depth = 16;
    int unsigned check_count = 0, mismatch_count = 0;
    int unsigned request_writes = 0, request_reads = 0, response_writes = 0, response_reads = 0;
    int unsigned discarded_requests = 0, discarded_responses = 0, reset_samples = 0;
    int unsigned request_full_samples = 0, response_full_samples = 0;
    int unsigned request_wraps = 0, response_wraps = 0;
    int unsigned epoch_request_writes = 0, epoch_response_writes = 0;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_imp = new("ap_imp", this);
        void'(uvm_config_db#(int unsigned)::get(this, "", "depth", depth));
    endfunction : build_phase

    function void check_result(bit passed, string message);
        if (!passed) begin
            mismatch_count++;
            `uvm_error("CDC_MISMATCH", message)
        end
    endfunction : check_result

    virtual function void write(ddr3_clock_domain_item tr);
        logic [96:0] request_data, ignored_request;
        logic [64:0] response_data, ignored_response;

        if (!tr.cpu_reset_n || !tr.ui_reset_n) begin
            reset_samples++;
            discarded_requests += request_queue.size();
            discarded_responses += response_queue.size();
            request_queue.delete();
            response_queue.delete();
            cpu_request_stalled = 0;
            ddr_request_stalled = 0;
            cpu_response_stalled = 0;
            ddr_response_stalled = 0;
            epoch_request_writes = 0;
            epoch_response_writes = 0;
            if (tr.cpu_sample)
                check_result(tr.cpu_req_ready === 0 && tr.cpu_rsp_valid === 0 && tr.cpu_init_calib_complete === 0,
                             "CPU interface active during reset");
            else
                check_result(tr.ddr_req_valid === 0 && tr.ddr_rsp_ready === 0,
                             "DDR interface active during reset");
            return;
        end

        if (tr.cpu_sample) begin
            request_data = {tr.cpu_req_write, tr.cpu_req_word_addr, tr.cpu_req_wdata, tr.cpu_req_wstrb};
            response_data = {tr.cpu_rsp_error, tr.cpu_rsp_rdata};

            if (cpu_request_stalled)
                check_result(tr.cpu_req_valid === 1 && request_data === cpu_held_request,
                             "Testbench request producer changed a stalled transfer");
            cpu_request_stalled = tr.cpu_req_valid && !tr.cpu_req_ready;
            cpu_held_request = request_data;

            if (!tr.cpu_init_calib_complete)
                check_result(tr.cpu_req_ready === 0, "Accepted a CPU request before calibration");
            if (request_queue.size() == depth && tr.cpu_req_valid && !tr.cpu_req_ready)
                request_full_samples++;
            if (tr.cpu_req_valid && tr.cpu_req_ready) begin
                request_queue.push_back(request_data);
                request_writes++;
                epoch_request_writes++;
                if (epoch_request_writes % (2*depth) == 0) request_wraps++;
                check_result(request_queue.size() <= depth, "Request FIFO overflow");
            end

            if (cpu_response_stalled)
                check_result(tr.cpu_rsp_valid === 1 && response_data === cpu_held_response,
                             "Bridge response changed under backpressure");
            cpu_response_stalled = tr.cpu_rsp_valid && !tr.cpu_rsp_ready;
            cpu_held_response = response_data;
            if (tr.cpu_rsp_valid) begin
                check_result(response_queue.size() != 0, "Response FIFO underflow or stale response");
                if (response_queue.size() != 0)
                    check_result(response_data === response_queue[0], "Response ordering/payload mismatch");
                if (tr.cpu_rsp_ready && response_queue.size() != 0) begin
                    ignored_response = response_queue.pop_front();
                    response_reads++;
                    check_count++;
                end
            end
        end
        else begin
            response_data = {tr.ddr_rsp_error, tr.ddr_rsp_rdata};
            request_data = {tr.ddr_req_write, tr.ddr_req_word_addr, tr.ddr_req_wdata, tr.ddr_req_wstrb};

            if (ddr_response_stalled)
                check_result(tr.ddr_rsp_valid === 1 && response_data === ddr_held_response,
                             "Testbench response producer changed a stalled transfer");
            ddr_response_stalled = tr.ddr_rsp_valid && !tr.ddr_rsp_ready;
            ddr_held_response = response_data;

            if (response_queue.size() == depth && tr.ddr_rsp_valid && !tr.ddr_rsp_ready)
                response_full_samples++;
            if (tr.ddr_rsp_valid && tr.ddr_rsp_ready) begin
                response_queue.push_back(response_data);
                response_writes++;
                epoch_response_writes++;
                if (epoch_response_writes % (2*depth) == 0) response_wraps++;
                check_result(response_queue.size() <= depth, "Response FIFO overflow");
            end

            if (ddr_request_stalled)
                check_result(tr.ddr_req_valid === 1 && request_data === ddr_held_request,
                             "Bridge request changed under backpressure");
            ddr_request_stalled = tr.ddr_req_valid && !tr.ddr_req_ready;
            ddr_held_request = request_data;
            if (tr.ddr_req_valid) begin
                check_result(request_queue.size() != 0, "Request FIFO underflow or stale request");
                if (request_queue.size() != 0)
                    check_result(request_data === request_queue[0], "Request ordering/payload mismatch");
                if (tr.ddr_req_ready && request_queue.size() != 0) begin
                    ignored_request = request_queue.pop_front();
                    request_reads++;
                    check_count++;
                end
            end
        end
    endfunction : write

    virtual function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        if (request_queue.size() || response_queue.size())
            check_result(0, "Accepted transfers remained after the final drain");
        check_result(request_writes == request_reads + discarded_requests,
                     "Request accounting mismatch");
        check_result(response_writes == response_reads + discarded_responses,
                     "Response accounting mismatch");
        if (!request_reads || !response_reads)
            check_result(0, "Both FIFO directions must deliver data");
        `uvm_info("CDC_SUMMARY",
            $sformatf("Checks: %0d, mismatches: %0d", check_count, mismatch_count), UVM_LOW)
        `uvm_info("CDC_ACTIVITY",
            $sformatf("Requests delivered: %0d, responses delivered: %0d, reset samples: %0d, reset discards: %0d/%0d, full samples: %0d/%0d, write-pointer wraps: %0d/%0d",
                      request_reads, response_reads, reset_samples, discarded_requests, discarded_responses,
                      request_full_samples, response_full_samples, request_wraps, response_wraps), UVM_LOW)
    endfunction : report_phase
endclass : ddr3_clock_domain_scoreboard
