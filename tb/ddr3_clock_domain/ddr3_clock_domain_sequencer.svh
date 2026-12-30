class ddr3_clock_domain_sequencer extends uvm_sequencer #(ddr3_clock_domain_item);
    `uvm_component_utils(ddr3_clock_domain_sequencer)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

endclass : ddr3_clock_domain_sequencer