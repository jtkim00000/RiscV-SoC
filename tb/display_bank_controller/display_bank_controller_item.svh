class display_bank_controller_item extends uvm_sequence_item;
    rand bit reset_n;
    rand bit row_valid;
    rand bit row_bank;
    rand bit [ROW_WIDTH-1:0] row_number;
    rand bit free_ready;
    rand bit cell_read_enable;
    rand bit [COL_WIDTH-1:0] cell_column;
    rand bit row_prepare;
    rand bit [ROW_WIDTH-1:0] prepare_row;
    rand bit row_done;
    logic row_ready;
    logic free_valid;
    logic free_bank;
    logic read_enable;
    logic read_bank;
    logic [COL_WIDTH-1:0] read_column;
    logic pixel_data_valid;
    logic underflow;
    constraint column_c {cell_column < BANK_NX;}
    `uvm_object_utils_begin(display_bank_controller_item)
        `uvm_field_int(reset_n, UVM_ALL_ON)
        `uvm_field_int(row_valid, UVM_ALL_ON)
        `uvm_field_int(row_bank, UVM_ALL_ON)
        `uvm_field_int(row_number, UVM_ALL_ON)
        `uvm_field_int(free_ready, UVM_ALL_ON)
        `uvm_field_int(cell_read_enable, UVM_ALL_ON)
        `uvm_field_int(cell_column, UVM_ALL_ON)
        `uvm_field_int(row_prepare, UVM_ALL_ON)
        `uvm_field_int(prepare_row, UVM_ALL_ON)
        `uvm_field_int(row_done, UVM_ALL_ON)
        `uvm_field_int(row_ready, UVM_ALL_ON)
        `uvm_field_int(free_valid, UVM_ALL_ON)
        `uvm_field_int(free_bank, UVM_ALL_ON)
        `uvm_field_int(read_enable, UVM_ALL_ON)
        `uvm_field_int(read_bank, UVM_ALL_ON)
        `uvm_field_int(read_column, UVM_ALL_ON)
        `uvm_field_int(pixel_data_valid, UVM_ALL_ON)
        `uvm_field_int(underflow, UVM_ALL_ON)
    `uvm_object_utils_end
    function new(string name="display_bank_controller_item");
        super.new(name);
    endfunction : new
endclass : display_bank_controller_item
