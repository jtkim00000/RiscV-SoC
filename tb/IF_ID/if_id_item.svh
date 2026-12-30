class if_id_item extends uvm_sequence_item;

    rand bit enable;
    rand bit FLUSH_E;
    rand bit [31:0] Instr_F, PC_F, PC_Plus_4_F;
    logic [31:0] Instr_D, PC_D, PC_Plus_4_D;

    `uvm_object_utils_begin(if_id_item)
        `uvm_field_int(enable, UVM_ALL_ON)
        `uvm_field_int(FLUSH_E, UVM_ALL_ON)
        `uvm_field_int(Instr_F, UVM_ALL_ON)
        `uvm_field_int(Instr_D, UVM_ALL_ON)
        `uvm_field_int(PC_F, UVM_ALL_ON)
        `uvm_field_int(PC_D, UVM_ALL_ON)
        `uvm_field_int(PC_Plus_4_F, UVM_ALL_ON)
        `uvm_field_int(PC_Plus_4_D, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "if_id_item");
        super.new(name);
    endfunction

endclass : if_id_item