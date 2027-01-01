class display_buffer_sequencer extends uvm_sequencer #(display_buffer_item);
    `uvm_component_utils(display_buffer_sequencer)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

endclass : display_buffer_sequencer