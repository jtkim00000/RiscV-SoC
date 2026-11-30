class stall_sequencer extends uvm_sequencer #(stall_item);
    `uvm_component_utils(stall_sequencer)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

endclass : stall_sequencer