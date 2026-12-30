class memory_access_unit_sequencer extends uvm_sequencer #(memory_access_unit_item);
    `uvm_component_utils(memory_access_unit_sequencer)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

endclass : memory_access_unit_sequencer