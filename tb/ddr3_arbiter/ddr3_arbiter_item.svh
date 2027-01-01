class ddr3_arbiter_item extends uvm_sequence_item;
    `uvm_object_utils(ddr3_arbiter_item)
    rand bit reset_n;
    rand bit cpu_req_valid;
    logic cpu_req_ready;
    rand bit cpu_req_write;
    rand bit [23:0] cpu_req_word_addr;
    rand bit [63:0] cpu_req_wdata;
    rand bit [7:0] cpu_req_wstrb;
    logic cpu_rsp_valid;
    rand bit cpu_rsp_ready;
    logic [63:0] cpu_rsp_rdata;
    logic cpu_rsp_error;
    rand bit display_req_valid;
    logic display_req_ready;
    rand bit display_req_write;
    rand bit [23:0] display_req_word_addr;
    rand bit [63:0] display_req_wdata;
    rand bit [7:0] display_req_wstrb;
    logic display_rsp_valid;
    rand bit display_rsp_ready;
    logic [63:0] display_rsp_rdata;
    logic display_rsp_error;
    logic req_valid;
    rand bit req_ready;
    logic req_write;
    logic [23:0] req_word_addr;
    logic [63:0] req_wdata;
    logic [7:0] req_wstrb;
    rand bit rsp_valid;
    logic rsp_ready;
    rand bit [63:0] rsp_rdata;
    rand bit rsp_error;
    constraint reset_c {reset_n dist {1:=99,0:=1};}
    function new(string name="ddr3_arbiter_item");super.new(name);endfunction
endclass : ddr3_arbiter_item
