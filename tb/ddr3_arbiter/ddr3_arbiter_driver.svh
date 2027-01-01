class ddr3_arbiter_driver extends uvm_driver #(ddr3_arbiter_item);
    `uvm_component_utils(ddr3_arbiter_driver)
    virtual ddr3_arbiter_if.TEST vif;
    bit wrapper_pending=0;
    function new(string name,uvm_component parent);super.new(name,parent);endfunction
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(virtual ddr3_arbiter_if.TEST)::get(this,"","vif",vif))
            `uvm_fatal("ARBITER_VIF","Missing interface")
    endfunction
    task run_phase(uvm_phase phase);
        ddr3_arbiter_item tr;
        forever begin
            seq_item_port.get_next_item(tr);
            @(vif.ddr3_arbiter_cb);
            // The wrapper produces one response per submitted request.
            if(!tr.reset_n || !vif.ddr3_arbiter_cbm.reset_n) wrapper_pending=0;
            else begin
                if(vif.ddr3_arbiter_cbm.req_valid && vif.ddr3_arbiter_cbm.req_ready) wrapper_pending=1;
                if(vif.ddr3_arbiter_cbm.rsp_valid && vif.ddr3_arbiter_cbm.rsp_ready) wrapper_pending=0;
            end
            vif.ddr3_arbiter_cb.reset_n<=tr.reset_n;
            vif.ddr3_arbiter_cb.req_ready<=tr.req_ready;
            vif.ddr3_arbiter_cb.cpu_rsp_ready<=tr.cpu_rsp_ready;
            vif.ddr3_arbiter_cb.display_rsp_ready<=tr.display_rsp_ready;
            // Hold each client request until accepted or reset.
            if(!tr.reset_n || !vif.ddr3_arbiter_cbm.cpu_req_valid || vif.ddr3_arbiter_cbm.cpu_req_ready) begin
                vif.ddr3_arbiter_cb.cpu_req_valid<=tr.reset_n && tr.cpu_req_valid;
                vif.ddr3_arbiter_cb.cpu_req_write<=tr.cpu_req_write;
                vif.ddr3_arbiter_cb.cpu_req_word_addr<=tr.cpu_req_word_addr;
                vif.ddr3_arbiter_cb.cpu_req_wdata<=tr.cpu_req_wdata;
                vif.ddr3_arbiter_cb.cpu_req_wstrb<=tr.cpu_req_wstrb;
            end
            // Hold each client request until accepted or reset.
            if(!tr.reset_n || !vif.ddr3_arbiter_cbm.display_req_valid || vif.ddr3_arbiter_cbm.display_req_ready) begin
                vif.ddr3_arbiter_cb.display_req_valid<=tr.reset_n && tr.display_req_valid;
                vif.ddr3_arbiter_cb.display_req_write<=tr.display_req_write;
                vif.ddr3_arbiter_cb.display_req_word_addr<=tr.display_req_word_addr;
                vif.ddr3_arbiter_cb.display_req_wdata<=tr.display_req_wdata;
                vif.ddr3_arbiter_cb.display_req_wstrb<=tr.display_req_wstrb;
            end
            // A valid response must also remain stable under backpressure.
            if(!tr.reset_n || !vif.ddr3_arbiter_cbm.rsp_valid || vif.ddr3_arbiter_cbm.rsp_ready) begin
                vif.ddr3_arbiter_cb.rsp_valid<=tr.reset_n && wrapper_pending && tr.rsp_valid;
                vif.ddr3_arbiter_cb.rsp_rdata<=tr.rsp_rdata;
                vif.ddr3_arbiter_cb.rsp_error<=tr.rsp_error;
            end
            seq_item_port.item_done();
        end
    endtask
endclass : ddr3_arbiter_driver
