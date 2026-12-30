class memory_access_unit_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(memory_access_unit_scoreboard)
    uvm_analysis_imp #(memory_access_unit_item, memory_access_unit_scoreboard) ap_imp;
    logic [7:0] reference_memory [bit [31:0]];
    memory_access_unit_item pending;
    bit active = 0, request_seen = 0, complete_expected = 0;
    bit invalid_request, expected_error;
    logic [31:0] expected_data;
    int unsigned byte_count, age;
    int unsigned check_count = 0, mismatch_count = 0;
    int unsigned load_count = 0, store_count = 0, error_count = 0, reset_count = 0;
    int unsigned request_wait_count = 0, response_wait_count = 0, calibration_wait_count = 0;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_imp = new("ap_imp", this);
    endfunction : build_phase

    function automatic logic [7:0] read_byte(bit [31:0] address);
        if (reference_memory.exists(address))
            return reference_memory[address];
        return address[7:0] ^ 8'hA5;
    endfunction : read_byte

    function void check_result(bit passed, string message);
        if (!passed) begin
            mismatch_count++;
            `uvm_error("MEM_ACCESS_MISMATCH", message)
        end
    endfunction : check_result

    virtual function void write(memory_access_unit_item tr);
        logic [7:0] expected_strobe;
        logic [31:0] temp;
        int unsigned lane;

        if (!tr.reset_n) begin
            reset_count++;
            check_result(tr.req_valid === 0 && tr.rsp_ready === 0 && tr.mem_stall === 0,
                  "Reset did not suppress handshakes and stall");
            active = 0;
            request_seen = 0;
            complete_expected = 0;
            return;
        end

        if (!active) begin
            check_result(tr.req_valid === 0 && tr.rsp_ready === 0, "Unexpected wrapper activity while idle");
            if (!(tr.load || tr.store)) begin
                check_result(tr.mem_stall === 0, "Idle CPU was stalled");
                return;
            end
            check_result(tr.mem_stall === 1, "Missing immediate stall for MEM instruction");
            pending = tr;
            active = 1;
            request_seen = 0;
            age = 0;
            case (tr.num_bytes)
                2'b00: byte_count = 1;
                2'b01: byte_count = 2;
                2'b11: byte_count = 4;
                default: byte_count = 0;
            endcase
            invalid_request = (byte_count == 0) || (tr.addr[31:27] != 0) ||
                              (int'(tr.addr[2:0]) + byte_count > 8) || (tr.load && tr.store);
            expected_error = invalid_request;
            expected_data = 0;
            complete_expected = invalid_request;
            return;
        end

        age++;
        check_result(age <= 100, "Transaction exceeded completion timeout");
        if (complete_expected) begin
            check_count++;
            check_result(tr.mem_stall === 0, "Completion did not release the pipeline");
            check_result(tr.read_data === expected_data,
                  $sformatf("addr=%08h size=%b sz=%b expected data=%08h got=%08h",
                            pending.addr, pending.num_bytes, pending.sz, expected_data, tr.read_data));
            check_result(tr.error === expected_error, "Incorrect completion error flag");
            check_result(tr.req_valid === 0 && tr.rsp_ready === 0, "Wrapper handshake repeated during completion");
            if (pending.load) load_count++;
            if (pending.store) store_count++;
            if (expected_error) error_count++;
            active = 0;
            complete_expected = 0;
            return;
        end

        check_result(tr.mem_stall === 1, "Pipeline released before transaction completion");
        if (!tr.init_calib_complete) calibration_wait_count++;
        if (!request_seen) begin
            check_result(tr.req_valid === tr.init_calib_complete, "Request not qualified by calibration");
            check_result(tr.rsp_ready === 0, "Response accepted before issuing a request");
            if (tr.req_valid) begin
                check_result(tr.req_write === pending.store, "Wrong wrapper operation");
                check_result(tr.req_word_addr === pending.addr[26:3], "Wrong aligned wrapper address");
                if (pending.store) begin
                    expected_strobe = 0;
                    for (int i = 0; i < byte_count; i++) begin
                        lane = int'(pending.addr[2:0]) + i;
                        expected_strobe[lane] = 1;
                        check_result(tr.req_wdata[lane*8 +: 8] === pending.write_data[i*8 +: 8], "Wrong store byte lane");
                    end
                    check_result(tr.req_wstrb === expected_strobe, "Wrong store byte mask");
                end
                else
                    check_result(tr.req_wstrb === 0, "Load asserted write byte strobes");
                if (tr.req_ready) request_seen = 1;
                else request_wait_count++;
            end
        end
        else begin
            check_result(tr.req_valid === 0, "Duplicate request while awaiting response");
            check_result(tr.rsp_ready === 1, "Response state did not assert ready");
            if (!tr.rsp_valid) response_wait_count++;
            if (tr.rsp_valid && tr.rsp_ready) begin
                expected_error = tr.rsp_error;
                expected_data = 0;
                if (!tr.rsp_error) begin
                    if (pending.store) begin
                        for (int i = 0; i < byte_count; i++)
                            reference_memory[pending.addr + i] = pending.write_data[i*8 +: 8];
                    end
                    else begin
                        temp = 0;
                        for (int i = 0; i < byte_count; i++)
                            temp[i*8 +: 8] = read_byte(pending.addr + i);
                        if (pending.sz && byte_count == 1)
                            expected_data = {{24{temp[7]}}, temp[7:0]};
                        else if (pending.sz && byte_count == 2)
                            expected_data = {{16{temp[15]}}, temp[15:0]};
                        else
                            expected_data = temp;
                    end
                end
                complete_expected = 1;
            end
        end
    endfunction : write

    virtual function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("MEM_ACCESS_SUMMARY",
            $sformatf("Checks: %0d, mismatches: %0d", check_count, mismatch_count), UVM_LOW)
        `uvm_info("MEM_ACCESS_ACTIVITY",
            $sformatf("Loads: %0d, stores: %0d, errors: %0d, reset samples: %0d, request waits: %0d, response waits: %0d, calibration waits: %0d",
                      load_count, store_count, error_count, reset_count,
                      request_wait_count, response_wait_count, calibration_wait_count), UVM_LOW)
        if (check_count == 0 || load_count == 0 || store_count == 0)
            `uvm_error("MEM_ACCESS_NO_CHECKS", "Loads and stores must both complete")
        if (active)
            `uvm_error("MEM_ACCESS_UNFINISHED", "Test ended with an outstanding operation")
    endfunction : report_phase
endclass : memory_access_unit_scoreboard
