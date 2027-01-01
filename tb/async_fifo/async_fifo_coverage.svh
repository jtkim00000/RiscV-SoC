class async_fifo_coverage extends uvm_subscriber #(async_fifo_item);
    `uvm_component_utils(async_fifo_coverage)
    function new(string name,uvm_component parent);super.new(name,parent);endfunction
    function void sample(async_fifo_item tr);endfunction
    function void write(async_fifo_item tr);sample(tr);endfunction
endclass
