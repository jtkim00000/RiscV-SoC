class memory_access_unit_driver extends uvm_driver #(memory_access_unit_item);
    `uvm_component_utils(memory_access_unit_driver)

    virtual memory_access_unit_if.TEST vif;
    logic [7:0] wrapper_memory [bit [31:0]];

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual memory_access_unit_if.TEST)::get(this, "", "vif", vif))
            `uvm_fatal(get_type_name(), "Didn't get handle to memory_access_unit_if")
    endfunction : build_phase

    function automatic logic [7:0] read_byte(bit [31:0] address);
        if (wrapper_memory.exists(address))
            return wrapper_memory[address];
        return address[7:0] ^ 8'hA5;
    endfunction : read_byte

    virtual task run_phase(uvm_phase phase);
        memory_access_unit_item tr;
        bit request_seen, response_seen, pending_write;
        bit [31:0] pending_addr;
        logic [63:0] pending_write_data, pending_read_data;
        logic [7:0] pending_strobe;
        int unsigned cycles, response_cycles;

        repeat (2) @(vif.memory_access_unit_cb);
        forever begin
            seq_item_port.get_next_item(tr);
            @(vif.memory_access_unit_cb);
            vif.memory_access_unit_cb.reset_n <= tr.reset_n;
            vif.memory_access_unit_cb.load <= tr.reset_n && tr.load;
            vif.memory_access_unit_cb.store <= tr.reset_n && tr.store;
            vif.memory_access_unit_cb.addr <= tr.addr;
            vif.memory_access_unit_cb.write_data <= tr.write_data;
            vif.memory_access_unit_cb.num_bytes <= tr.num_bytes;
            vif.memory_access_unit_cb.sz <= tr.sz;
            vif.memory_access_unit_cb.init_calib_complete <= 0;
            vif.memory_access_unit_cb.req_ready <= 0;
            vif.memory_access_unit_cb.rsp_valid <= 0;
            vif.memory_access_unit_cb.rsp_error <= 0;
            vif.memory_access_unit_cb.rsp_rdata <= 0;

            request_seen = 0;
            response_seen = 0;
            cycles = 0;
            response_cycles = 0;

            if (!tr.reset_n) begin
                repeat (2) @(vif.memory_access_unit_cb);
            end
            else begin
                forever begin
                    @(vif.memory_access_unit_cb);
                    cycles++;
                    if (cycles > 100)
                        `uvm_fatal("MEM_ACCESS_TIMEOUT", "Memory access did not complete")

                    vif.memory_access_unit_cb.init_calib_complete <= (cycles > tr.calibration_delay);
                    vif.memory_access_unit_cb.req_ready <= (cycles > tr.request_delay) && !request_seen;

                    if (vif.memory_access_unit_cbm.req_valid && vif.memory_access_unit_cbm.req_ready) begin
                        if (request_seen)
                            `uvm_fatal("MEM_ACCESS_DUPLICATE", "Duplicate wrapper request")
                        request_seen = 1;
                        pending_write = vif.memory_access_unit_cbm.req_write;
                        pending_addr = {5'd0, vif.memory_access_unit_cbm.req_word_addr, 3'b000};
                        pending_write_data = vif.memory_access_unit_cbm.req_wdata;
                        pending_strobe = vif.memory_access_unit_cbm.req_wstrb;
                        pending_read_data = '0;
                        for (int i = 0; i < 8; i++)
                            pending_read_data[i*8 +: 8] = read_byte(pending_addr + i);
                        vif.memory_access_unit_cb.req_ready <= 0;
                    end

                    if (vif.memory_access_unit_cbm.rsp_valid && vif.memory_access_unit_cbm.rsp_ready) begin
                        if (!request_seen || response_seen)
                            `uvm_fatal("MEM_ACCESS_RESPONSE", "Unexpected response handshake")
                        response_seen = 1;
                        // This wrapper model leaves memory unchanged on failed writes.
                        if (pending_write && !tr.inject_error)
                            for (int i = 0; i < 8; i++)
                                if (pending_strobe[i])
                                    wrapper_memory[pending_addr + i] = pending_write_data[i*8 +: 8];
                        vif.memory_access_unit_cb.rsp_valid <= 0;
                        vif.memory_access_unit_cb.rsp_error <= 0;
                    end
                    else if (request_seen && !response_seen && !vif.memory_access_unit_cbm.rsp_valid) begin
                        if (response_cycles >= tr.response_delay) begin
                            vif.memory_access_unit_cb.rsp_valid <= 1;
                            vif.memory_access_unit_cb.rsp_error <= tr.inject_error;
                            vif.memory_access_unit_cb.rsp_rdata <= pending_write ? 64'd0 : pending_read_data;
                        end
                        else
                            response_cycles++;
                    end

                    if (!vif.memory_access_unit_cbm.mem_stall) begin
                        vif.memory_access_unit_cb.load <= 0;
                        vif.memory_access_unit_cb.store <= 0;
                        vif.memory_access_unit_cb.req_ready <= 0;
                        vif.memory_access_unit_cb.rsp_valid <= 0;
                        break;
                    end
                end
                @(vif.memory_access_unit_cb);
            end
            seq_item_port.item_done();
        end
    endtask : run_phase
endclass : memory_access_unit_driver
