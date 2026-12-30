class if_id_driver extends uvm_driver #(if_id_item);
    `uvm_component_utils(if_id_driver)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual if_id_if.TEST vif;

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db #(virtual if_id_if.TEST)::get(this, "", "vif", vif)) begin
            `uvm_fatal(get_type_name(), "Didn't get handle to virtual interface if_id_if")
        end
    endfunction : build_phase

    virtual task run_phase(uvm_phase phase);
        if_id_item tr;

        forever begin
            seq_item_port.get_next_item(tr);

            @(vif.if_id_cb);
            vif.if_id_cb.enable <= tr.enable;
            vif.if_id_cb.FLUSH_E <= tr.FLUSH_E;
            vif.if_id_cb.Instr_F <= tr.Instr_F;
            vif.if_id_cb.PC_F <= tr.PC_F;
            vif.if_id_cb.PC_Plus_4_F <= tr.PC_Plus_4_F;

            @(vif.if_id_cb);

            seq_item_port.item_done();

        end
        
    endtask : run_phase

endclass : if_id_driver