class display_row_reader_driver extends uvm_driver #(display_row_reader_item);
    `uvm_component_utils(display_row_reader_driver)
    virtual display_row_reader_if.TEST vif;
    function new(string name,uvm_component parent);
        super.new(name,parent);
    endfunction : new
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(virtual display_row_reader_if.TEST)::get(this,"","vif",vif))
            `uvm_fatal(get_type_name(),"Didn't get display_row_reader_if")
    endfunction : build_phase
    virtual task run_phase(uvm_phase phase);
        display_row_reader_item tr;
        bit bank_taken,pending;
        int cycles,response_cycles,response_count,publish_cycles;
        logic[63:0] pending_data;
        forever begin
            seq_item_port.get_next_item(tr);
            @(vif.display_row_reader_cb);
            vif.display_row_reader_cb.reset_n<=tr.reset_n;
            vif.display_row_reader_cb.framebuffer_base<=tr.framebuffer_base;
            vif.display_row_reader_cb.free_bank<=tr.free_bank;
            vif.display_row_reader_cb.free_valid<=0;
            vif.display_row_reader_cb.init_calib_complete<=0;
            vif.display_row_reader_cb.req_ready<=0;
            vif.display_row_reader_cb.rsp_valid<=0;
            vif.display_row_reader_cb.rsp_error<=0;
            vif.display_row_reader_cb.rsp_rdata<=0;
            vif.display_row_reader_cb.row_ready<=0;
            bank_taken=0; pending=0; cycles=0;
            response_cycles=0; response_count=0; publish_cycles=0;
            if(!tr.reset_n) repeat(2) @(vif.display_row_reader_cb);
            else begin
                forever begin
                    @(vif.display_row_reader_cb);
                    cycles++;
                    if(cycles>2000) `uvm_fatal("ROW_TIMEOUT","Row reader did not finish")
                    vif.display_row_reader_cb.init_calib_complete<=cycles>tr.calibration_delay;
                    vif.display_row_reader_cb.free_valid<=!bank_taken && cycles>tr.bank_delay;
                    vif.display_row_reader_cb.req_ready<=!pending && (cycles%(tr.request_delay+1)==0);
                    if(vif.display_row_reader_cbm.free_valid && vif.display_row_reader_cbm.free_ready) begin
                        bank_taken=1;
                        vif.display_row_reader_cb.free_valid<=0;
                    end
                    if(vif.display_row_reader_cbm.req_valid && vif.display_row_reader_cbm.req_ready) begin
                        pending=1; response_cycles=0;
                        pending_data={tr.response_seed[63:32]^ {8'd0,vif.display_row_reader_cbm.req_word_addr},
                                      tr.response_seed[31:0]+ {8'd0,vif.display_row_reader_cbm.req_word_addr}};
                        vif.display_row_reader_cb.req_ready<=0;
                    end
                    if(vif.display_row_reader_cbm.rsp_valid && vif.display_row_reader_cbm.rsp_ready) begin
                        pending=0; response_count++;
                        vif.display_row_reader_cb.rsp_valid<=0;
                        vif.display_row_reader_cb.rsp_error<=0;
                    end else if(pending && !vif.display_row_reader_cbm.rsp_valid) begin
                        if(response_cycles>=tr.response_delay) begin
                            vif.display_row_reader_cb.rsp_valid<=1;
                            vif.display_row_reader_cb.rsp_rdata<=pending_data;
                            vif.display_row_reader_cb.rsp_error<=tr.inject_error && response_count==tr.error_pair;
                        end else response_cycles++;
                    end
                    if(vif.display_row_reader_cbm.row_valid) begin
                        vif.display_row_reader_cb.row_ready<=publish_cycles>=tr.publish_delay;
                        publish_cycles++;
                    end
                    if((vif.display_row_reader_cbm.row_valid && vif.display_row_reader_cbm.row_ready) || vif.display_row_reader_cbm.error)
                        break;
                end
                vif.display_row_reader_cb.free_valid<=0;
                vif.display_row_reader_cb.req_ready<=0;
                vif.display_row_reader_cb.rsp_valid<=0;
                vif.display_row_reader_cb.row_ready<=0;
                repeat(2) @(vif.display_row_reader_cb);
            end
            seq_item_port.item_done();
        end
    endtask : run_phase
endclass : display_row_reader_driver
