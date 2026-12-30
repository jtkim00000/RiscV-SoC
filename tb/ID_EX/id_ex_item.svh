class id_ex_item extends uvm_sequence_item;

    rand bit enable;
    rand bit FLUSH_E;
    rand bit [31:0] PC_D;
    rand bit [31:0] Instr_D;
    rand bit [31:0] Imm_D;
    rand bit [31:0] RS1_D;
    rand bit [31:0] RS2_D;
    rand bit [31:0] PC_Plus_4_D;
    rand bit [1:0] REG_MUX_D;
    rand bit REG_EN_D;
    rand bit WE_D;
    rand bit SZ_D;
    rand bit [1:0] NUM_BYTES_D;
    rand bit JUMP_D;
    rand bit JALR_D;
    rand bit [3:0] ALU_SEL_D;
    rand bit ALUMUX1_D;
    rand bit ALUMUX2_D;
    rand bit BR_EN_D;
    rand bit [2:0] MUL_SEL_D;
    logic [31:0] PC_E;
    logic [31:0] Instr_E;
    logic [31:0] Imm_E;
    logic [31:0] RS1_E;
    logic [31:0] RS2_E;
    logic [31:0] PC_Plus_4_E;
    logic [1:0] REG_MUX_E;
    logic REG_EN_E;
    logic WE_E;
    logic SZ_E;
    logic [1:0] NUM_BYTES_E;
    logic JUMP_E;
    logic JALR_E;
    logic [3:0] ALU_SEL_E;
    logic ALUMUX1_E;
    logic ALUMUX2_E;
    logic BR_EN_E;
    logic [2:0] MUL_SEL_E;

    `uvm_object_utils_begin(id_ex_item)
        `uvm_field_int(enable, UVM_ALL_ON)
        `uvm_field_int(FLUSH_E, UVM_ALL_ON)
        `uvm_field_int(PC_D, UVM_ALL_ON)
        `uvm_field_int(Instr_D, UVM_ALL_ON)
        `uvm_field_int(Imm_D, UVM_ALL_ON)
        `uvm_field_int(RS1_D, UVM_ALL_ON)
        `uvm_field_int(RS2_D, UVM_ALL_ON)
        `uvm_field_int(PC_Plus_4_D, UVM_ALL_ON)
        `uvm_field_int(REG_MUX_D, UVM_ALL_ON)
        `uvm_field_int(REG_EN_D, UVM_ALL_ON)
        `uvm_field_int(WE_D, UVM_ALL_ON)
        `uvm_field_int(SZ_D, UVM_ALL_ON)
        `uvm_field_int(NUM_BYTES_D, UVM_ALL_ON)
        `uvm_field_int(JUMP_D, UVM_ALL_ON)
        `uvm_field_int(JALR_D, UVM_ALL_ON)
        `uvm_field_int(ALU_SEL_D, UVM_ALL_ON)
        `uvm_field_int(ALUMUX1_D, UVM_ALL_ON)
        `uvm_field_int(ALUMUX2_D, UVM_ALL_ON)
        `uvm_field_int(BR_EN_D, UVM_ALL_ON)
        `uvm_field_int(MUL_SEL_D, UVM_ALL_ON)
        `uvm_field_int(PC_E, UVM_ALL_ON)
        `uvm_field_int(Instr_E, UVM_ALL_ON)
        `uvm_field_int(Imm_E, UVM_ALL_ON)
        `uvm_field_int(RS1_E, UVM_ALL_ON)
        `uvm_field_int(RS2_E, UVM_ALL_ON)
        `uvm_field_int(PC_Plus_4_E, UVM_ALL_ON)
        `uvm_field_int(REG_MUX_E, UVM_ALL_ON)
        `uvm_field_int(REG_EN_E, UVM_ALL_ON)
        `uvm_field_int(WE_E, UVM_ALL_ON)
        `uvm_field_int(SZ_E, UVM_ALL_ON)
        `uvm_field_int(NUM_BYTES_E, UVM_ALL_ON)
        `uvm_field_int(JUMP_E, UVM_ALL_ON)
        `uvm_field_int(JALR_E, UVM_ALL_ON)
        `uvm_field_int(ALU_SEL_E, UVM_ALL_ON)
        `uvm_field_int(ALUMUX1_E, UVM_ALL_ON)
        `uvm_field_int(ALUMUX2_E, UVM_ALL_ON)
        `uvm_field_int(BR_EN_E, UVM_ALL_ON)
        `uvm_field_int(MUL_SEL_E, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "id_ex_item");
        super.new(name);
    endfunction : new

endclass : id_ex_item
