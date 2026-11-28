class if_id_coverage extends uvm_subscriber #(if_id_item);
    `uvm_component_utils(if_id_coverage)

    covergroup cg_if_id_transaction with function sample(
        bit FLUSH_E
    );
        option.per_instance = 1;

        cp_reset: coverpoint FLUSH_E {
            bins load_cycle  = {0};
            bins reset_cycle = {1};
        }
    endgroup : cg_if_id_transaction

    if_id_item trans;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        cg_if_id_transaction = new();
    endfunction : new

    virtual function void write(if_id_item t);
        cg_if_id_transaction.sample(t.FLUSH_E);
    endfunction : write
endclass : if_id_coverage