class id_ex_coverage extends uvm_subscriber #(id_ex_item);
    `uvm_component_utils(id_ex_coverage)

    covergroup cg_id_ex_transaction with function sample(
        bit FLUSH_E
    );
        option.per_instance = 1;

        cp_reset: coverpoint FLUSH_E {
            bins load_cycle  = {0};
            bins reset_cycle = {1};
        }
    endgroup : cg_id_ex_transaction

    id_ex_item trans;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        cg_id_ex_transaction = new();
    endfunction : new

    virtual function void write(id_ex_item t);
        cg_id_ex_transaction.sample(t.FLUSH_E);
    endfunction : write
endclass : id_ex_coverage