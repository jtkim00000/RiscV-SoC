class forward_driver extends uvm_driver #(forward_item);
    `uvm_component_utils(forward_driver)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual forwarding_unit_if.TEST vif;

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db #(virtual forwarding_unit_if.TEST)::get(this, "", "vif", vif)) begin
            `uvm_fatal(get_type_name(), "Didn't get handle to virtual intereface forward_if");
        end
    endfunction : build_phase

    virtual task run_phase(uvm_phase phase);
        forward_item tr;

        forever begin
            seq_item_port.get_next_item(tr);

            @(vif.forward_cb)
            vif.forward_cb.Instr_E <= tr.Instr_E;
            vif.forward_cb.Instr_M <= tr.Instr_M;
            vif.forward_cb.Instr_W <= tr.Instr_W;

            @(vif.forward_cb)
            seq_item_port.item_done();
        end

    endtask : run_phase

endclass : forward_driver