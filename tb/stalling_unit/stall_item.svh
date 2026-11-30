class stall_item extends uvm_sequence_item;
    
    rand bit [31:0] Instr_F, Instr_D;
    randc bit [6:0] opcode;
    logic Instr_MUX;

    constraint instr_opcode_c {
        opcode inside {
            7'b0010011,
            7'b0000011,
            7'b1100111,
            7'b1110011,
            7'b0100011,
            7'b1100011,
            7'b0110111,
            7'b0010111,
            7'b1101111,
            7'b0000000
        };
    }

    constraint instr_register_c {
        Instr_D[11:7] <= 5'd3;
        Instr_F[19:15] <= 5'd3;
        Instr_F[24:20] <= 5'd3;
    }

    constraint instr_c {
        Instr_D[6:0] == opcode;
    }

    `uvm_object_utils_begin(stall_item)
        `uvm_field_int(Instr_F, UVM_ALL_ON)
        `uvm_field_int(Instr_D, UVM_ALL_ON)
        `uvm_field_int(opcode, UVM_ALL_ON)
        `uvm_field_int(Instr_MUX, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "stall_item");
        super.new(name);
    endfunction : new

endclass : stall_item