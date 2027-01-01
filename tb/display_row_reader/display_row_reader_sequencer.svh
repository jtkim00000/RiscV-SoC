class display_row_reader_sequencer extends uvm_sequencer #(display_row_reader_item);
    `uvm_component_utils(display_row_reader_sequencer)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

endclass : display_row_reader_sequencer