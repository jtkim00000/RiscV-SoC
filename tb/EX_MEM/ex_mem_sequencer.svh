class ex_mem_sequencer extends uvm_sequencer #(ex_mem_item);
    `uvm_component_utils(ex_mem_sequencer)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

endclass : ex_mem_sequencer