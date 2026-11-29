class forward_sequence extends uvm_sequence #(forward_item);
    `uvm_object_utils(forward_sequence)

    function new(string name = "forward_sequence");
        super.new(name);
    endfunction : new

    virtual task body();
        req = forward_item::type_id::create("req");
        repeat (500) begin
            start_item(req);
            if(!req.randomize())
                `uvm_fatal("FORWARD_RAND", "Could not randomize this forward item")
            finish_item(req);
        end
    endtask : body

endclass : forward_sequence