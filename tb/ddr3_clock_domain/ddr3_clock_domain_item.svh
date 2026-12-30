class ddr3_clock_domain_item extends uvm_sequence_item;
    rand bit  cpu_reset_n;
    rand bit  ui_reset_n;
    rand bit  cpu_req_valid;
    logic  cpu_req_ready;
    rand bit  cpu_req_write;
    rand bit [23:0] cpu_req_word_addr;
    rand bit [63:0] cpu_req_wdata;
    rand bit [7:0] cpu_req_wstrb;
    logic  cpu_rsp_valid;
    rand bit  cpu_rsp_ready;
    logic [63:0] cpu_rsp_rdata;
    logic  cpu_rsp_error;
    logic  cpu_init_calib_complete;
    logic  ddr_req_valid;
    rand bit  ddr_req_ready;
    logic  ddr_req_write;
    logic [23:0] ddr_req_word_addr;
    logic [63:0] ddr_req_wdata;
    logic [7:0] ddr_req_wstrb;
    rand bit  ddr_rsp_valid;
    logic  ddr_rsp_ready;
    rand bit [63:0] ddr_rsp_rdata;
    rand bit  ddr_rsp_error;
    logic  ddr_init_calib_complete;
    bit cpu_sample;
    bit drain = 0;

    constraint traffic_c {
        cpu_reset_n dist {0 := 1, 1 := 49};
        ui_reset_n dist {0 := 1, 1 := 49};
        cpu_req_valid dist {0 := 1, 1 := 4};
        ddr_rsp_valid dist {0 := 1, 1 := 4};
        cpu_rsp_ready dist {0 := 4, 1 := 1};
        ddr_req_ready dist {0 := 4, 1 := 1};
    }

    `uvm_object_utils_begin(ddr3_clock_domain_item)
        `uvm_field_int(cpu_reset_n, UVM_ALL_ON)
        `uvm_field_int(ui_reset_n, UVM_ALL_ON)
        `uvm_field_int(cpu_req_valid, UVM_ALL_ON)
        `uvm_field_int(cpu_req_ready, UVM_ALL_ON)
        `uvm_field_int(cpu_req_write, UVM_ALL_ON)
        `uvm_field_int(cpu_req_word_addr, UVM_ALL_ON)
        `uvm_field_int(cpu_req_wdata, UVM_ALL_ON)
        `uvm_field_int(cpu_req_wstrb, UVM_ALL_ON)
        `uvm_field_int(cpu_rsp_valid, UVM_ALL_ON)
        `uvm_field_int(cpu_rsp_ready, UVM_ALL_ON)
        `uvm_field_int(cpu_rsp_rdata, UVM_ALL_ON)
        `uvm_field_int(cpu_rsp_error, UVM_ALL_ON)
        `uvm_field_int(cpu_init_calib_complete, UVM_ALL_ON)
        `uvm_field_int(ddr_req_valid, UVM_ALL_ON)
        `uvm_field_int(ddr_req_ready, UVM_ALL_ON)
        `uvm_field_int(ddr_req_write, UVM_ALL_ON)
        `uvm_field_int(ddr_req_word_addr, UVM_ALL_ON)
        `uvm_field_int(ddr_req_wdata, UVM_ALL_ON)
        `uvm_field_int(ddr_req_wstrb, UVM_ALL_ON)
        `uvm_field_int(ddr_rsp_valid, UVM_ALL_ON)
        `uvm_field_int(ddr_rsp_ready, UVM_ALL_ON)
        `uvm_field_int(ddr_rsp_rdata, UVM_ALL_ON)
        `uvm_field_int(ddr_rsp_error, UVM_ALL_ON)
        `uvm_field_int(ddr_init_calib_complete, UVM_ALL_ON)
        `uvm_field_int(cpu_sample, UVM_ALL_ON)
        `uvm_field_int(drain, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "ddr3_clock_domain_item");
        super.new(name);
    endfunction : new
endclass : ddr3_clock_domain_item
