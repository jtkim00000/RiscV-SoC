class ddr3_clock_domain_driver extends uvm_driver #(ddr3_clock_domain_item);
    `uvm_component_utils(ddr3_clock_domain_driver)
    virtual ddr3_clock_domain_if.TEST vif;
    int unsigned depth = 16;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual ddr3_clock_domain_if.TEST)::get(this, "", "vif", vif))
            `uvm_fatal(get_type_name(), "Didn't get handle to ddr3_clock_domain_if")
        void'(uvm_config_db#(int unsigned)::get(this, "", "depth", depth));
    endfunction : build_phase

    virtual task run_phase(uvm_phase phase);
        ddr3_clock_domain_item tr;
        forever begin
            seq_item_port.get_next_item(tr);
            if (tr.drain) begin
                // Stop producers after any held transfer is accepted, then drain.
                fork
                    begin
                        @(vif.ddr3_clock_domain_cpu_cb);
                        vif.ddr3_clock_domain_cpu_cb.cpu_reset_n <= 1;
                        vif.ddr3_clock_domain_cpu_cb.cpu_rsp_ready <= 1;
                        while (vif.ddr3_clock_domain_cpu_cbm.cpu_req_valid && !vif.ddr3_clock_domain_cpu_cbm.cpu_req_ready)
                            @(vif.ddr3_clock_domain_cpu_cb);
                        vif.ddr3_clock_domain_cpu_cb.cpu_req_valid <= 0;
                    end
                    begin
                        @(vif.ddr3_clock_domain_ddr_cb);
                        vif.ddr3_clock_domain_ddr_cb.ui_reset_n <= 1;
                        vif.ddr3_clock_domain_ddr_cb.ddr_init_calib_complete <= 1;
                        vif.ddr3_clock_domain_ddr_cb.ddr_req_ready <= 1;
                        while (vif.ddr3_clock_domain_ddr_cbm.ddr_rsp_valid && !vif.ddr3_clock_domain_ddr_cbm.ddr_rsp_ready)
                            @(vif.ddr3_clock_domain_ddr_cb);
                        vif.ddr3_clock_domain_ddr_cb.ddr_rsp_valid <= 0;
                    end
                join
                repeat (4*depth + 8) @(vif.ddr3_clock_domain_cpu_cb);
                repeat (4*depth + 8) @(vif.ddr3_clock_domain_ddr_cb);
            end
            else begin
                fork
                    begin
                        @(vif.ddr3_clock_domain_cpu_cb);
                        vif.ddr3_clock_domain_cpu_cb.cpu_reset_n <= tr.cpu_reset_n;
                        vif.ddr3_clock_domain_cpu_cb.cpu_rsp_ready <= tr.cpu_rsp_ready;
                        // A producer must hold valid/data while ready is low.
                        if (!tr.cpu_reset_n || !vif.ddr3_clock_domain_cpu_cbm.cpu_req_valid || vif.ddr3_clock_domain_cpu_cbm.cpu_req_ready) begin
                            vif.ddr3_clock_domain_cpu_cb.cpu_req_valid <= tr.cpu_reset_n && tr.cpu_req_valid;
                            vif.ddr3_clock_domain_cpu_cb.cpu_req_write <= tr.cpu_req_write;
                            vif.ddr3_clock_domain_cpu_cb.cpu_req_word_addr <= tr.cpu_req_word_addr;
                            vif.ddr3_clock_domain_cpu_cb.cpu_req_wdata <= tr.cpu_req_wdata;
                            vif.ddr3_clock_domain_cpu_cb.cpu_req_wstrb <= tr.cpu_req_wstrb;
                        end
                        @(vif.ddr3_clock_domain_cpu_cb);
                    end
                    begin
                        @(vif.ddr3_clock_domain_ddr_cb);
                        vif.ddr3_clock_domain_ddr_cb.ui_reset_n <= tr.ui_reset_n;
                        vif.ddr3_clock_domain_ddr_cb.ddr_init_calib_complete <= 1;
                        vif.ddr3_clock_domain_ddr_cb.ddr_req_ready <= tr.ddr_req_ready;
                        if (!tr.ui_reset_n || !vif.ddr3_clock_domain_ddr_cbm.ddr_rsp_valid || vif.ddr3_clock_domain_ddr_cbm.ddr_rsp_ready) begin
                            vif.ddr3_clock_domain_ddr_cb.ddr_rsp_valid <= tr.ui_reset_n && tr.ddr_rsp_valid;
                            vif.ddr3_clock_domain_ddr_cb.ddr_rsp_rdata <= tr.ddr_rsp_rdata;
                            vif.ddr3_clock_domain_ddr_cb.ddr_rsp_error <= tr.ddr_rsp_error;
                        end
                        @(vif.ddr3_clock_domain_ddr_cb);
                    end
                join
            end
            seq_item_port.item_done();
        end
    endtask : run_phase
endclass : ddr3_clock_domain_driver
