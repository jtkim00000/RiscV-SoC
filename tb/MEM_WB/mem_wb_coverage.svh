class mem_wb_coverage extends uvm_subscriber #(mem_wb_item);
    `uvm_component_utils(mem_wb_coverage)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    function void sample(mem_wb_item t);
    endfunction : sample

    virtual function void write(mem_wb_item t);
        sample(t);
    endfunction : write

endclass : mem_wb_coverage
