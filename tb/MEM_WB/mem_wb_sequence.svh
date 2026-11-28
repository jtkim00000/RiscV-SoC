class mem_wb_sequence extends uvm_sequence #(mem_wb_item);
    `uvm_object_utils(mem_wb_sequence)

    function new(string name = "mem_wb_sequence");
        super.new(name);
    endfunction : new

    virtual task body();
        repeat (50) begin
            req = mem_wb_item::type_id::create("req");
            start_item(req);
            if (!req.randomize())
                `uvm_fatal("MEM_WB_RAND", "Could not randomize MEM_WB item")
            finish_item(req);
        end
    endtask : body

endclass : mem_wb_sequence