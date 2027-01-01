class ddr3_arbiter_monitor extends uvm_monitor;
    `uvm_component_utils(ddr3_arbiter_monitor)
    virtual ddr3_arbiter_if.MONITOR vif;
    uvm_analysis_port #(ddr3_arbiter_item) mon_analysis_port;
    function new(string name,uvm_component parent);super.new(name,parent);endfunction
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);mon_analysis_port=new("mon_analysis_port",this);
        if(!uvm_config_db#(virtual ddr3_arbiter_if.MONITOR)::get(this,"","vif",vif))
            `uvm_fatal("ARBITER_VIF","Missing interface")
    endfunction
    task run_phase(uvm_phase phase);
        ddr3_arbiter_item tr;
        forever begin
            @(vif.ddr3_arbiter_cbm);
            tr=ddr3_arbiter_item::type_id::create("tr");
            tr.reset_n=vif.ddr3_arbiter_cbm.reset_n;
            tr.cpu_req_valid=vif.ddr3_arbiter_cbm.cpu_req_valid;
            tr.cpu_req_ready=vif.ddr3_arbiter_cbm.cpu_req_ready;
            tr.cpu_req_write=vif.ddr3_arbiter_cbm.cpu_req_write;
            tr.cpu_req_word_addr=vif.ddr3_arbiter_cbm.cpu_req_word_addr;
            tr.cpu_req_wdata=vif.ddr3_arbiter_cbm.cpu_req_wdata;
            tr.cpu_req_wstrb=vif.ddr3_arbiter_cbm.cpu_req_wstrb;
            tr.cpu_rsp_valid=vif.ddr3_arbiter_cbm.cpu_rsp_valid;
            tr.cpu_rsp_ready=vif.ddr3_arbiter_cbm.cpu_rsp_ready;
            tr.cpu_rsp_rdata=vif.ddr3_arbiter_cbm.cpu_rsp_rdata;
            tr.cpu_rsp_error=vif.ddr3_arbiter_cbm.cpu_rsp_error;
            tr.display_req_valid=vif.ddr3_arbiter_cbm.display_req_valid;
            tr.display_req_ready=vif.ddr3_arbiter_cbm.display_req_ready;
            tr.display_req_write=vif.ddr3_arbiter_cbm.display_req_write;
            tr.display_req_word_addr=vif.ddr3_arbiter_cbm.display_req_word_addr;
            tr.display_req_wdata=vif.ddr3_arbiter_cbm.display_req_wdata;
            tr.display_req_wstrb=vif.ddr3_arbiter_cbm.display_req_wstrb;
            tr.display_rsp_valid=vif.ddr3_arbiter_cbm.display_rsp_valid;
            tr.display_rsp_ready=vif.ddr3_arbiter_cbm.display_rsp_ready;
            tr.display_rsp_rdata=vif.ddr3_arbiter_cbm.display_rsp_rdata;
            tr.display_rsp_error=vif.ddr3_arbiter_cbm.display_rsp_error;
            tr.req_valid=vif.ddr3_arbiter_cbm.req_valid;
            tr.req_ready=vif.ddr3_arbiter_cbm.req_ready;
            tr.req_write=vif.ddr3_arbiter_cbm.req_write;
            tr.req_word_addr=vif.ddr3_arbiter_cbm.req_word_addr;
            tr.req_wdata=vif.ddr3_arbiter_cbm.req_wdata;
            tr.req_wstrb=vif.ddr3_arbiter_cbm.req_wstrb;
            tr.rsp_valid=vif.ddr3_arbiter_cbm.rsp_valid;
            tr.rsp_ready=vif.ddr3_arbiter_cbm.rsp_ready;
            tr.rsp_rdata=vif.ddr3_arbiter_cbm.rsp_rdata;
            tr.rsp_error=vif.ddr3_arbiter_cbm.rsp_error;
            mon_analysis_port.write(tr);
        end
    endtask
endclass : ddr3_arbiter_monitor
