class display_row_reader_monitor extends uvm_monitor;
    `uvm_component_utils(display_row_reader_monitor)
    virtual display_row_reader_if.MONITOR vif;
    uvm_analysis_port #(display_row_reader_item) mon_analysis_port;
    function new(string name,uvm_component parent);
        super.new(name,parent);
    endfunction : new
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        mon_analysis_port=new("mon_analysis_port",this);
        if(!uvm_config_db#(virtual display_row_reader_if.MONITOR)::get(this,"","vif",vif))
            `uvm_fatal(get_type_name(),"Didn't get display_row_reader_if")
    endfunction : build_phase
    virtual task run_phase(uvm_phase phase);
        display_row_reader_item tr;
        forever begin
            @(vif.display_row_reader_cbm);
            tr=display_row_reader_item::type_id::create("tr",this);
            tr.reset_n=vif.display_row_reader_cbm.reset_n;
            tr.init_calib_complete=vif.display_row_reader_cbm.init_calib_complete;
            tr.framebuffer_base=vif.display_row_reader_cbm.framebuffer_base;
            tr.req_ready=vif.display_row_reader_cbm.req_ready;
            tr.rsp_valid=vif.display_row_reader_cbm.rsp_valid;
            tr.rsp_rdata=vif.display_row_reader_cbm.rsp_rdata;
            tr.rsp_error=vif.display_row_reader_cbm.rsp_error;
            tr.free_valid=vif.display_row_reader_cbm.free_valid;
            tr.free_bank=vif.display_row_reader_cbm.free_bank;
            tr.row_ready=vif.display_row_reader_cbm.row_ready;
            tr.req_valid=vif.display_row_reader_cbm.req_valid;
            tr.req_write=vif.display_row_reader_cbm.req_write;
            tr.req_word_addr=vif.display_row_reader_cbm.req_word_addr;
            tr.req_wdata=vif.display_row_reader_cbm.req_wdata;
            tr.req_wstrb=vif.display_row_reader_cbm.req_wstrb;
            tr.rsp_ready=vif.display_row_reader_cbm.rsp_ready;
            tr.write_enable=vif.display_row_reader_cbm.write_enable;
            tr.write_bank=vif.display_row_reader_cbm.write_bank;
            tr.write_column=vif.display_row_reader_cbm.write_column;
            tr.write_data=vif.display_row_reader_cbm.write_data;
            tr.free_ready=vif.display_row_reader_cbm.free_ready;
            tr.row_valid=vif.display_row_reader_cbm.row_valid;
            tr.row_bank=vif.display_row_reader_cbm.row_bank;
            tr.row_number=vif.display_row_reader_cbm.row_number;
            tr.error=vif.display_row_reader_cbm.error;
            mon_analysis_port.write(tr);
        end
    endtask : run_phase
endclass : display_row_reader_monitor
