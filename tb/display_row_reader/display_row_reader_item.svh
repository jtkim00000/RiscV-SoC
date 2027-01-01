class display_row_reader_item extends uvm_sequence_item;
    rand bit reset_n;
    logic init_calib_complete;
    rand bit [31:0] framebuffer_base;
    logic req_ready;
    logic rsp_valid;
    logic [63:0] rsp_rdata;
    logic rsp_error;
    logic free_valid;
    rand bit free_bank;
    logic row_ready;
    logic req_valid;
    logic req_write;
    logic [23:0] req_word_addr;
    logic [63:0] req_wdata;
    logic [7:0] req_wstrb;
    logic rsp_ready;
    logic write_enable;
    logic write_bank;
    logic [COL_WIDTH-1:0] write_column;
    logic [31:0] write_data;
    logic free_ready;
    logic row_valid;
    logic row_bank;
    logic [ROW_WIDTH-1:0] row_number;
    logic error;
    rand int unsigned calibration_delay, bank_delay, request_delay, response_delay, publish_delay;
    rand bit [63:0] response_seed;
    rand bit inject_error;
    rand int unsigned error_pair;
    constraint traffic_c {
        framebuffer_base inside {[32'h4000:32'h10000]};
        framebuffer_base[2:0]==0;
        calibration_delay inside {[0:3]};
        bank_delay inside {[0:3]};
        request_delay inside {[0:4]};
        response_delay inside {[0:4]};
        publish_delay inside {[0:4]};
        error_pair < READER_NX/2;
    }
    `uvm_object_utils_begin(display_row_reader_item)
        `uvm_field_int(reset_n, UVM_ALL_ON)
        `uvm_field_int(init_calib_complete, UVM_ALL_ON)
        `uvm_field_int(framebuffer_base, UVM_ALL_ON)
        `uvm_field_int(req_ready, UVM_ALL_ON)
        `uvm_field_int(rsp_valid, UVM_ALL_ON)
        `uvm_field_int(rsp_rdata, UVM_ALL_ON)
        `uvm_field_int(rsp_error, UVM_ALL_ON)
        `uvm_field_int(free_valid, UVM_ALL_ON)
        `uvm_field_int(free_bank, UVM_ALL_ON)
        `uvm_field_int(row_ready, UVM_ALL_ON)
        `uvm_field_int(req_valid, UVM_ALL_ON)
        `uvm_field_int(req_write, UVM_ALL_ON)
        `uvm_field_int(req_word_addr, UVM_ALL_ON)
        `uvm_field_int(req_wdata, UVM_ALL_ON)
        `uvm_field_int(req_wstrb, UVM_ALL_ON)
        `uvm_field_int(rsp_ready, UVM_ALL_ON)
        `uvm_field_int(write_enable, UVM_ALL_ON)
        `uvm_field_int(write_bank, UVM_ALL_ON)
        `uvm_field_int(write_column, UVM_ALL_ON)
        `uvm_field_int(write_data, UVM_ALL_ON)
        `uvm_field_int(free_ready, UVM_ALL_ON)
        `uvm_field_int(row_valid, UVM_ALL_ON)
        `uvm_field_int(row_bank, UVM_ALL_ON)
        `uvm_field_int(row_number, UVM_ALL_ON)
        `uvm_field_int(error, UVM_ALL_ON)
        `uvm_field_int(calibration_delay, UVM_ALL_ON)
        `uvm_field_int(bank_delay, UVM_ALL_ON)
        `uvm_field_int(request_delay, UVM_ALL_ON)
        `uvm_field_int(response_delay, UVM_ALL_ON)
        `uvm_field_int(publish_delay, UVM_ALL_ON)
        `uvm_field_int(response_seed, UVM_ALL_ON)
        `uvm_field_int(inject_error, UVM_ALL_ON)
        `uvm_field_int(error_pair, UVM_ALL_ON)
    `uvm_object_utils_end
    function new(string name="display_row_reader_item");
        super.new(name);
    endfunction : new
endclass : display_row_reader_item
