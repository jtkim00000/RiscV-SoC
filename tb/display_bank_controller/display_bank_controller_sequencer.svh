class display_bank_controller_sequencer extends uvm_sequencer #(display_bank_controller_item);
    `uvm_component_utils(display_bank_controller_sequencer)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

endclass : display_bank_controller_sequencer