class memory_access_unit_coverage extends uvm_subscriber #(memory_access_unit_item);
    `uvm_component_utils(memory_access_unit_coverage)

    covergroup cg_memory_access_unit_transaction with function sample(memory_access_unit_item t);
        option.per_instance = 1;
        cp_store: coverpoint t.store;
        cp_sz: coverpoint t.sz;
        cp_num_bytes: coverpoint t.num_bytes {
            bins one = {2'b00};
            bins two = {2'b01};
            bins four = {2'b11};
        }
        cp_offset: coverpoint t.addr[2:0] { bins offsets[] = {[0:7]}; }
        cp_error: coverpoint t.error;
        size_offset: cross cp_num_bytes, cp_offset;
    endgroup : cg_memory_access_unit_transaction

    function new(string name, uvm_component parent);
        super.new(name, parent);
        cg_memory_access_unit_transaction = new();
    endfunction : new

    virtual function void write(memory_access_unit_item t);
        if (t.reset_n && !t.mem_stall && (t.load || t.store))
            cg_memory_access_unit_transaction.sample(t);
    endfunction : write
endclass : memory_access_unit_coverage
