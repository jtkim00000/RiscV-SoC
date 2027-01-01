class ex_mem_item extends uvm_sequence_item;

    rand bit enable;
    rand bit [31:0] Instr_E;
    rand bit [31:0] Imm_E;
    rand bit [31:0] ALU_E;
    rand bit [31:0] MUL_E;
    rand bit [31:0] RS2_E;
    rand bit [31:0] PC_Plus_4_E;
    rand bit [2:0] REG_MUX_E;
    rand bit REG_EN_E;
    rand bit WE_E;
    rand bit SZ_E;
    rand bit [1:0] NUM_BYTES_E;
    logic [31:0] Instr_M;
    logic [31:0] Imm_M;
    logic [31:0] ALU_M;
    logic [31:0] MUL_M;
    logic [31:0] RS2_M;
    logic [31:0] PC_Plus_4_M;
    logic [2:0] REG_MUX_M;
    logic REG_EN_M;
    logic WE_M;
    logic SZ_M;
    logic [1:0] NUM_BYTES_M;

    `uvm_object_utils_begin(ex_mem_item)
        `uvm_field_int(enable, UVM_ALL_ON)
        `uvm_field_int(Instr_E, UVM_ALL_ON)
        `uvm_field_int(Imm_E, UVM_ALL_ON)
        `uvm_field_int(ALU_E, UVM_ALL_ON)
        `uvm_field_int(MUL_E, UVM_ALL_ON)
        `uvm_field_int(RS2_E, UVM_ALL_ON)
        `uvm_field_int(PC_Plus_4_E, UVM_ALL_ON)
        `uvm_field_int(REG_MUX_E, UVM_ALL_ON)
        `uvm_field_int(REG_EN_E, UVM_ALL_ON)
        `uvm_field_int(WE_E, UVM_ALL_ON)
        `uvm_field_int(SZ_E, UVM_ALL_ON)
        `uvm_field_int(NUM_BYTES_E, UVM_ALL_ON)
        `uvm_field_int(Instr_M, UVM_ALL_ON)
        `uvm_field_int(Imm_M, UVM_ALL_ON)
        `uvm_field_int(ALU_M, UVM_ALL_ON)
        `uvm_field_int(MUL_M, UVM_ALL_ON)
        `uvm_field_int(RS2_M, UVM_ALL_ON)
        `uvm_field_int(PC_Plus_4_M, UVM_ALL_ON)
        `uvm_field_int(REG_MUX_M, UVM_ALL_ON)
        `uvm_field_int(REG_EN_M, UVM_ALL_ON)
        `uvm_field_int(WE_M, UVM_ALL_ON)
        `uvm_field_int(SZ_M, UVM_ALL_ON)
        `uvm_field_int(NUM_BYTES_M, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "ex_mem_item");
        super.new(name);
    endfunction : new

endclass : ex_mem_item
