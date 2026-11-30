class stall_coverage extends uvm_subscriber #(stall_item);
    `uvm_component_utils(stall_coverage)

    covergroup cg_stall_transaction with function sample(
        logic Instr_MUX
    );
        option.per_instance = 1;

        cp_Instr_MUX: coverpoint Instr_MUX {
            bins no_match  = {0};
            bins match = {1};
        }
        
    endgroup : cg_stall_transaction

    stall_item trans;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        cg_stall_transaction = new();
    endfunction : new

    virtual function void write(stall_item t);
        cg_stall_transaction.sample(t.Instr_MUX);
    endfunction : write
endclass : stall_coverage