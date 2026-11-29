class forward_item extends uvm_sequence_item;
    
    rand bit [31:0] Instr_E, Instr_M, Instr_W;
    rand bit REG_EN_M, REG_EN_W;
    logic [1:0] RS1_MUX, RS2_MUX;

    constraint instr_opcode_c {
        Instr_M[11:7] <= 5'd3; 
        Instr_W[11:7] <= 5'd3;
        Instr_E[19:15] <= 5'd3; 
        Instr_E[24:20] <= 5'd3;
    }

    constraint dist_en_c {
        REG_EN_M dist {
            1'b0 := 5,
            1'b1 := 95
        };
        REG_EN_W dist {
            1'b0 := 5,
            1'b1 := 95
        };
    }

    `uvm_object_utils_begin(forward_item)
        `uvm_field_int(Instr_E, UVM_ALL_ON)
        `uvm_field_int(Instr_M, UVM_ALL_ON)
        `uvm_field_int(Instr_W, UVM_ALL_ON)
        `uvm_field_int(REG_EN_M, UVM_ALL_ON)
        `uvm_field_int(REG_EN_W, UVM_ALL_ON)
        `uvm_field_int(RS1_MUX, UVM_ALL_ON)
        `uvm_field_int(RS2_MUX, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "forward_item");
        super.new(name);
    endfunction : new

endclass : forward_item