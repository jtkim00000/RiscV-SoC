class ddr3_arbiter_sequencer extends uvm_sequencer #(ddr3_arbiter_item);
    `uvm_component_utils(ddr3_arbiter_sequencer)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

endclass : ddr3_arbiter_sequencer