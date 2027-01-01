class display_bank_controller_monitor extends uvm_monitor;
    `uvm_component_utils(display_bank_controller_monitor)
    virtual display_bank_controller_if.MONITOR vif;
    uvm_analysis_port #(display_bank_controller_item) mon_analysis_port;
    function new(string name,uvm_component parent);
        super.new(name,parent);
    endfunction : new
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        mon_analysis_port=new("mon_analysis_port",this);
        if(!uvm_config_db#(virtual display_bank_controller_if.MONITOR)::get(this,"","vif",vif))
            `uvm_fatal(get_type_name(),"Didn't get display_bank_controller_if")
    endfunction : build_phase
    virtual task run_phase(uvm_phase phase);
        display_bank_controller_item tr;
        forever begin
            @(vif.display_bank_controller_cbm);
            tr=display_bank_controller_item::type_id::create("tr",this);
            tr.reset_n=vif.display_bank_controller_cbm.reset_n;
            tr.row_valid=vif.display_bank_controller_cbm.row_valid;
            tr.row_bank=vif.display_bank_controller_cbm.row_bank;
            tr.row_number=vif.display_bank_controller_cbm.row_number;
            tr.free_ready=vif.display_bank_controller_cbm.free_ready;
            tr.cell_read_enable=vif.display_bank_controller_cbm.cell_read_enable;
            tr.cell_column=vif.display_bank_controller_cbm.cell_column;
            tr.row_prepare=vif.display_bank_controller_cbm.row_prepare;
            tr.prepare_row=vif.display_bank_controller_cbm.prepare_row;
            tr.row_done=vif.display_bank_controller_cbm.row_done;
            tr.row_ready=vif.display_bank_controller_cbm.row_ready;
            tr.free_valid=vif.display_bank_controller_cbm.free_valid;
            tr.free_bank=vif.display_bank_controller_cbm.free_bank;
            tr.read_enable=vif.display_bank_controller_cbm.read_enable;
            tr.read_bank=vif.display_bank_controller_cbm.read_bank;
            tr.read_column=vif.display_bank_controller_cbm.read_column;
            tr.pixel_data_valid=vif.display_bank_controller_cbm.pixel_data_valid;
            tr.underflow=vif.display_bank_controller_cbm.underflow;
            mon_analysis_port.write(tr);
        end
    endtask : run_phase
endclass : display_bank_controller_monitor
