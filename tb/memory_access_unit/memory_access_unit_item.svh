class memory_access_unit_item extends uvm_sequence_item;
    rand bit  reset_n;
    logic  init_calib_complete;
    logic  req_ready;
    logic [63:0] rsp_rdata;
    logic  rsp_error;
    logic  rsp_valid;
    rand bit  load;
    rand bit  store;
    rand bit [31:0] addr;
    rand bit [31:0] write_data;
    rand bit [1:0] num_bytes;
    rand bit  sz;
    logic  req_valid;
    logic  req_write;
    logic [23:0] req_word_addr;
    logic [63:0] req_wdata;
    logic  rsp_ready;
    logic [7:0] req_wstrb;
    logic [31:0] read_data;
    logic  mem_stall;
    logic  error;
    rand int unsigned request_delay, response_delay, calibration_delay;
    rand bit inject_error;

    constraint access_c {
        addr < 64;
        num_bytes != 2'b10;
        load != store;
        request_delay inside {[0:4]};
        response_delay inside {[0:4]};
        calibration_delay inside {[0:3]};
        reset_n dist {0 := 5, 1 := 95};
        inject_error dist {0 := 9, 1 := 1};
    }

    `uvm_object_utils_begin(memory_access_unit_item)
        `uvm_field_int(reset_n, UVM_ALL_ON)
        `uvm_field_int(init_calib_complete, UVM_ALL_ON)
        `uvm_field_int(req_ready, UVM_ALL_ON)
        `uvm_field_int(rsp_rdata, UVM_ALL_ON)
        `uvm_field_int(rsp_error, UVM_ALL_ON)
        `uvm_field_int(rsp_valid, UVM_ALL_ON)
        `uvm_field_int(load, UVM_ALL_ON)
        `uvm_field_int(store, UVM_ALL_ON)
        `uvm_field_int(addr, UVM_ALL_ON)
        `uvm_field_int(write_data, UVM_ALL_ON)
        `uvm_field_int(num_bytes, UVM_ALL_ON)
        `uvm_field_int(sz, UVM_ALL_ON)
        `uvm_field_int(req_valid, UVM_ALL_ON)
        `uvm_field_int(req_write, UVM_ALL_ON)
        `uvm_field_int(req_word_addr, UVM_ALL_ON)
        `uvm_field_int(req_wdata, UVM_ALL_ON)
        `uvm_field_int(rsp_ready, UVM_ALL_ON)
        `uvm_field_int(req_wstrb, UVM_ALL_ON)
        `uvm_field_int(read_data, UVM_ALL_ON)
        `uvm_field_int(mem_stall, UVM_ALL_ON)
        `uvm_field_int(error, UVM_ALL_ON)
        `uvm_field_int(request_delay, UVM_ALL_ON)
        `uvm_field_int(response_delay, UVM_ALL_ON)
        `uvm_field_int(calibration_delay, UVM_ALL_ON)
        `uvm_field_int(inject_error, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "memory_access_unit_item");
        super.new(name);
    endfunction : new
endclass : memory_access_unit_item
