class mem_wb_item extends uvm_sequence_item;

    rand bit enable;
    rand bit [31:0] Instr_M;
    rand bit [31:0] Imm_M;
    rand bit [31:0] ALU_M;
    rand bit [31:0] MEM_M;
    rand bit [31:0] MUL_M;
    rand bit [31:0] PC_Plus_4_M;
    rand bit [1:0] REG_MUX_M;
    rand bit REG_EN_M;
    logic [31:0] Instr_W;
    logic [31:0] Imm_W;
    logic [31:0] ALU_W;
    logic [31:0] MEM_W;
    logic [31:0] MUL_W;
    logic [31:0] PC_Plus_4_W;
    logic [1:0] REG_MUX_W;
    logic REG_EN_W;

    `uvm_object_utils_begin(mem_wb_item)
        `uvm_field_int(enable, UVM_ALL_ON)
        `uvm_field_int(Instr_M, UVM_ALL_ON)
        `uvm_field_int(Imm_M, UVM_ALL_ON)
        `uvm_field_int(ALU_M, UVM_ALL_ON)
        `uvm_field_int(MEM_M, UVM_ALL_ON)
        `uvm_field_int(MUL_M, UVM_ALL_ON)
        `uvm_field_int(PC_Plus_4_M, UVM_ALL_ON)
        `uvm_field_int(REG_MUX_M, UVM_ALL_ON)
        `uvm_field_int(REG_EN_M, UVM_ALL_ON)
        `uvm_field_int(Instr_W, UVM_ALL_ON)
        `uvm_field_int(Imm_W, UVM_ALL_ON)
        `uvm_field_int(ALU_W, UVM_ALL_ON)
        `uvm_field_int(MEM_W, UVM_ALL_ON)
        `uvm_field_int(MUL_W, UVM_ALL_ON)
        `uvm_field_int(PC_Plus_4_W, UVM_ALL_ON)
        `uvm_field_int(REG_MUX_W, UVM_ALL_ON)
        `uvm_field_int(REG_EN_W, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "mem_wb_item");
        super.new(name);
    endfunction : new

endclass : mem_wb_item
