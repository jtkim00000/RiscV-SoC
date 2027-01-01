class display_buffer_item extends uvm_sequence_item;
    `uvm_object_utils_begin(display_buffer_item)
        `uvm_field_int(write_enable, UVM_ALL_ON)
        `uvm_field_int(write_bank, UVM_ALL_ON)
        `uvm_field_int(write_column, UVM_ALL_ON)
        `uvm_field_int(write_data, UVM_ALL_ON)
        `uvm_field_int(read_enable, UVM_ALL_ON)
        `uvm_field_int(read_bank, UVM_ALL_ON)
        `uvm_field_int(read_column, UVM_ALL_ON)
        `uvm_field_int(read_data, UVM_ALL_ON)
        `uvm_field_int(read_sample, UVM_ALL_ON)
    `uvm_object_utils_end

    rand bit write_enable, write_bank, read_enable, read_bank;
    rand bit [BUFFER_COL_WIDTH-1:0] write_column, read_column;
    rand bit [31:0] write_data;
    logic [31:0] read_data;
    bit read_sample;

    constraint columns_c {
        write_column < BUFFER_NX;
        read_column < BUFFER_NX;
        // The future controller owns each bank exclusively while displaying it.
        if (write_enable && read_enable) read_bank != write_bank;
    }
    function new(string name="display_buffer_item");
        super.new(name);
    endfunction : new
endclass : display_buffer_item
