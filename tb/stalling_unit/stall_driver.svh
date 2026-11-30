class stall_driver extends uvm_driver #(stall_item);
    `uvm_component_utils(stall_driver)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual stalling_unit_if.TEST vif;

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db #(virtual stalling_unit_if.TEST)::get(this, "", "vif", vif)) begin
            `uvm_fatal(get_type_name(), "Didn't get handle to virtual intereface stall_if");
        end
    endfunction : build_phase

    virtual task run_phase(uvm_phase phase);
        stall_item tr;

        forever begin
            seq_item_port.get_next_item(tr);

            @(vif.stall_cb)
            vif.stall_cb.Instr_F <= tr.Instr_F;
            vif.stall_cb.Instr_D <= tr.Instr_D;

            @(vif.stall_cb)
            seq_item_port.item_done();
        end

    endtask : run_phase

endclass : stall_driver