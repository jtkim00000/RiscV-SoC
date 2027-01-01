class ddr3_arbiter_coverage extends uvm_subscriber #(ddr3_arbiter_item);
    `uvm_component_utils(ddr3_arbiter_coverage)
    function new(string name,uvm_component parent);super.new(name,parent);endfunction
    function void sample(ddr3_arbiter_item tr);endfunction
    function void write(ddr3_arbiter_item tr);sample(tr);endfunction
endclass
