class if_id_sequencer extends uvm_sequencer #(if_id_item);
    `uvm_component_utils(if_id_sequencer)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

endclass : if_id_sequencer