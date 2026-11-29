class forward_sequencer extends uvm_sequencer #(forward_item);
    `uvm_component_utils(forward_sequencer)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

endclass : forward_sequencer