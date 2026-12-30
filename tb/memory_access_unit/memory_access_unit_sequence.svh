class memory_access_unit_sequence extends uvm_sequence #(memory_access_unit_item);
    `uvm_object_utils(memory_access_unit_sequence)

    function new(string name = "memory_access_unit_sequence");
        super.new(name);
    endfunction : new

    virtual task body();
        repeat (200) begin
            req = memory_access_unit_item::type_id::create("req");
            start_item(req);
            if (!req.randomize())
                `uvm_fatal("MEM_ACCESS_RAND", "Could not randomize memory_access_unit item")
            finish_item(req);
        end
    endtask : body

endclass : memory_access_unit_sequence