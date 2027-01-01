class display_bank_controller_driver extends uvm_driver #(display_bank_controller_item);
    `uvm_component_utils(display_bank_controller_driver)
    virtual display_bank_controller_if.TEST vif;
    function new(string name,uvm_component parent);
        super.new(name,parent);
    endfunction : new
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(virtual display_bank_controller_if.TEST)::get(this,"","vif",vif))
            `uvm_fatal(get_type_name(),"Didn't get display_bank_controller_if")
    endfunction : build_phase
    virtual task run_phase(uvm_phase phase);
        display_bank_controller_item tr;
        forever begin
            seq_item_port.get_next_item(tr);
            @(vif.display_bank_controller_cb);
            vif.display_bank_controller_cb.reset_n<=tr.reset_n;
            vif.display_bank_controller_cb.row_valid<=tr.row_valid;
            vif.display_bank_controller_cb.row_bank<=tr.row_bank;
            vif.display_bank_controller_cb.row_number<=tr.row_number;
            vif.display_bank_controller_cb.free_ready<=tr.free_ready;
            vif.display_bank_controller_cb.cell_read_enable<=tr.cell_read_enable;
            vif.display_bank_controller_cb.cell_column<=tr.cell_column;
            vif.display_bank_controller_cb.row_prepare<=tr.row_prepare;
            vif.display_bank_controller_cb.prepare_row<=tr.prepare_row;
            vif.display_bank_controller_cb.row_done<=tr.row_done;
            seq_item_port.item_done();
        end
    endtask : run_phase
endclass : display_bank_controller_driver
