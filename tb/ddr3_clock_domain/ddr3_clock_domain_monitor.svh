class ddr3_clock_domain_monitor extends uvm_monitor;
    `uvm_component_utils(ddr3_clock_domain_monitor)
    virtual ddr3_clock_domain_if.MONITOR vif;
    uvm_analysis_port #(ddr3_clock_domain_item) mon_analysis_port;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        mon_analysis_port = new("mon_analysis_port", this);
        if (!uvm_config_db#(virtual ddr3_clock_domain_if.MONITOR)::get(this, "", "vif", vif))
            `uvm_fatal(get_type_name(), "Didn't get handle to ddr3_clock_domain_if")
    endfunction : build_phase

    task monitor_cpu();
        ddr3_clock_domain_item tr;
        forever begin
            @(vif.ddr3_clock_domain_cpu_cbm);
            tr = ddr3_clock_domain_item::type_id::create("tr", this);
            tr.cpu_sample = 1;
            tr.cpu_reset_n = vif.ddr3_clock_domain_cpu_cbm.cpu_reset_n;
            tr.ui_reset_n = vif.ddr3_clock_domain_cpu_cbm.ui_reset_n;
            tr.cpu_req_valid = vif.ddr3_clock_domain_cpu_cbm.cpu_req_valid;
            tr.cpu_req_write = vif.ddr3_clock_domain_cpu_cbm.cpu_req_write;
            tr.cpu_req_word_addr = vif.ddr3_clock_domain_cpu_cbm.cpu_req_word_addr;
            tr.cpu_req_wdata = vif.ddr3_clock_domain_cpu_cbm.cpu_req_wdata;
            tr.cpu_req_wstrb = vif.ddr3_clock_domain_cpu_cbm.cpu_req_wstrb;
            tr.cpu_rsp_ready = vif.ddr3_clock_domain_cpu_cbm.cpu_rsp_ready;
            tr.cpu_req_ready = vif.ddr3_clock_domain_cpu_cbm.cpu_req_ready;
            tr.cpu_rsp_valid = vif.ddr3_clock_domain_cpu_cbm.cpu_rsp_valid;
            tr.cpu_rsp_rdata = vif.ddr3_clock_domain_cpu_cbm.cpu_rsp_rdata;
            tr.cpu_rsp_error = vif.ddr3_clock_domain_cpu_cbm.cpu_rsp_error;
            tr.cpu_init_calib_complete = vif.ddr3_clock_domain_cpu_cbm.cpu_init_calib_complete;
            mon_analysis_port.write(tr);
        end
    endtask : monitor_cpu

    task monitor_ddr();
        ddr3_clock_domain_item tr;
        forever begin
            @(vif.ddr3_clock_domain_ddr_cbm);
            tr = ddr3_clock_domain_item::type_id::create("tr", this);
            tr.cpu_sample = 0;
            tr.cpu_reset_n = vif.ddr3_clock_domain_ddr_cbm.cpu_reset_n;
            tr.ui_reset_n = vif.ddr3_clock_domain_ddr_cbm.ui_reset_n;
            tr.ddr_req_ready = vif.ddr3_clock_domain_ddr_cbm.ddr_req_ready;
            tr.ddr_rsp_valid = vif.ddr3_clock_domain_ddr_cbm.ddr_rsp_valid;
            tr.ddr_rsp_rdata = vif.ddr3_clock_domain_ddr_cbm.ddr_rsp_rdata;
            tr.ddr_rsp_error = vif.ddr3_clock_domain_ddr_cbm.ddr_rsp_error;
            tr.ddr_init_calib_complete = vif.ddr3_clock_domain_ddr_cbm.ddr_init_calib_complete;
            tr.ddr_req_valid = vif.ddr3_clock_domain_ddr_cbm.ddr_req_valid;
            tr.ddr_req_write = vif.ddr3_clock_domain_ddr_cbm.ddr_req_write;
            tr.ddr_req_word_addr = vif.ddr3_clock_domain_ddr_cbm.ddr_req_word_addr;
            tr.ddr_req_wdata = vif.ddr3_clock_domain_ddr_cbm.ddr_req_wdata;
            tr.ddr_req_wstrb = vif.ddr3_clock_domain_ddr_cbm.ddr_req_wstrb;
            tr.ddr_rsp_ready = vif.ddr3_clock_domain_ddr_cbm.ddr_rsp_ready;
            mon_analysis_port.write(tr);
        end
    endtask : monitor_ddr

    virtual task run_phase(uvm_phase phase);
        fork
            monitor_cpu();
            monitor_ddr();
        join
    endtask : run_phase
endclass : ddr3_clock_domain_monitor
