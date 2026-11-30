class stall_sequence extends uvm_sequence #(stall_item);
    `uvm_object_utils(stall_sequence)

    function new(string name = "stall_sequence");
        super.new(name);
    endfunction : new

    virtual task body();
        req = stall_item::type_id::create("req");
        repeat (500) begin
            start_item(req);
            if(!req.randomize())
                `uvm_fatal("STALL_RAND", "Could not randomize this stall item")
            finish_item(req);
        end
    endtask : body

endclass : stall_sequence