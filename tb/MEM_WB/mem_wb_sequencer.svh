class mem_wb_sequencer extends uvm_sequencer #(mem_wb_item);
    `uvm_component_utils(mem_wb_sequencer)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

endclass : mem_wb_sequencer