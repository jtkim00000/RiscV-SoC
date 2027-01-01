class pixel_mapper_sequencer extends uvm_sequencer #(pixel_mapper_item);
    `uvm_component_utils(pixel_mapper_sequencer)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

endclass : pixel_mapper_sequencer
