class id_ex_sequencer extends uvm_sequencer #(id_ex_item);
    `uvm_component_utils(id_ex_sequencer)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

endclass : id_ex_sequencer