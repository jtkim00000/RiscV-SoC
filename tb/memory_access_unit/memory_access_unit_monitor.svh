class memory_access_unit_monitor extends uvm_monitor;
    `uvm_component_utils(memory_access_unit_monitor)
    virtual memory_access_unit_if.MONITOR vif;
    uvm_analysis_port #(memory_access_unit_item) mon_analysis_port;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        mon_analysis_port = new("mon_analysis_port", this);
        if (!uvm_config_db#(virtual memory_access_unit_if.MONITOR)::get(this, "", "vif", vif))
            `uvm_fatal(get_type_name(), "Didn't get handle to memory_access_unit_if")
    endfunction : build_phase

    virtual task run_phase(uvm_phase phase);
        memory_access_unit_item tr;
        forever begin
            @(vif.memory_access_unit_cbm);
            tr = memory_access_unit_item::type_id::create("tr", this);
            tr.reset_n = vif.memory_access_unit_cbm.reset_n;
            tr.init_calib_complete = vif.memory_access_unit_cbm.init_calib_complete;
            tr.req_ready = vif.memory_access_unit_cbm.req_ready;
            tr.rsp_rdata = vif.memory_access_unit_cbm.rsp_rdata;
            tr.rsp_error = vif.memory_access_unit_cbm.rsp_error;
            tr.rsp_valid = vif.memory_access_unit_cbm.rsp_valid;
            tr.load = vif.memory_access_unit_cbm.load;
            tr.store = vif.memory_access_unit_cbm.store;
            tr.addr = vif.memory_access_unit_cbm.addr;
            tr.write_data = vif.memory_access_unit_cbm.write_data;
            tr.num_bytes = vif.memory_access_unit_cbm.num_bytes;
            tr.sz = vif.memory_access_unit_cbm.sz;
            tr.req_valid = vif.memory_access_unit_cbm.req_valid;
            tr.req_write = vif.memory_access_unit_cbm.req_write;
            tr.req_word_addr = vif.memory_access_unit_cbm.req_word_addr;
            tr.req_wdata = vif.memory_access_unit_cbm.req_wdata;
            tr.rsp_ready = vif.memory_access_unit_cbm.rsp_ready;
            tr.req_wstrb = vif.memory_access_unit_cbm.req_wstrb;
            tr.read_data = vif.memory_access_unit_cbm.read_data;
            tr.mem_stall = vif.memory_access_unit_cbm.mem_stall;
            tr.error = vif.memory_access_unit_cbm.error;
            mon_analysis_port.write(tr);
        end
    endtask : run_phase
endclass : memory_access_unit_monitor
