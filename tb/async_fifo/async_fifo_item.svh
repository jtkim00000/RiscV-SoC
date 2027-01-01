class async_fifo_item extends uvm_sequence_item;
    `uvm_object_utils(async_fifo_item)
    rand bit write_reset_n, read_reset_n, write_valid, read_ready;
    rand bit [DATA_WIDTH-1:0] write_data;
    bit write_sample, drain;
    logic write_ready, read_valid;
    logic [DATA_WIDTH-1:0] read_data;
    constraint reset_c {write_reset_n dist {1:=99,0:=1}; read_reset_n dist {1:=99,0:=1};}
    function new(string name="async_fifo_item"); super.new(name); endfunction
endclass
