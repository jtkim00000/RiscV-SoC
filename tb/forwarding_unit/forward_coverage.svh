class forward_coverage extends uvm_subscriber #(forward_item);
    `uvm_component_utils(forward_coverage)

    covergroup cg_forward_transaction with function sample(
        logic [1:0] RS1_MUX,
        logic [1:0] RS2_MUX
    );
        option.per_instance = 1;

        cp_rs1: coverpoint RS1_MUX {
            bins no_match  = {0};
            bins match_M = {1};
            bins match_W = {2};
        }

        cp_rs2: coverpoint RS2_MUX {
            bins no_match  = {0};
            bins match_M = {1};
            bins match_W = {2};
        }

    endgroup : cg_forward_transaction

    forward_item trans;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        cg_forward_transaction = new();
    endfunction : new

    virtual function void write(forward_item t);
        cg_forward_transaction.sample(t.RS1_MUX, t.RS2_MUX);
    endfunction : write
endclass : forward_coverage