class ex_mem_coverage extends uvm_subscriber #(ex_mem_item);
    `uvm_component_utils(ex_mem_coverage)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    function void sample(ex_mem_item t);
    endfunction : sample

    virtual function void write(ex_mem_item t);
        sample(t);
    endfunction : write

endclass : ex_mem_coverage
