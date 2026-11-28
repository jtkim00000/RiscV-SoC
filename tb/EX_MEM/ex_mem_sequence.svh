class ex_mem_sequence extends uvm_sequence #(ex_mem_item);
    `uvm_object_utils(ex_mem_sequence)

    function new(string name = "ex_mem_sequence");
        super.new(name);
    endfunction : new

    virtual task body();
        repeat (50) begin
            req = ex_mem_item::type_id::create("req");
            start_item(req);
            if (!req.randomize())
                `uvm_fatal("EX_MEM_RAND", "Could not randomize EX_MEM item")
            finish_item(req);
        end
    endtask : body

endclass : ex_mem_sequence