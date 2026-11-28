class if_id_sequence extends uvm_sequence #(if_id_item);
    `uvm_object_utils(if_id_sequence)

    function new(string name = "if_id_sequence");
        super.new(name);
    endfunction : new

    virtual task body();
        repeat (50) begin
            req = if_id_item::type_id::create("req");
            start_item(req);
            if (!req.randomize())
                `uvm_fatal("IF_ID_RAND", "Could not randomize IF_ID item")
            finish_item(req);
        end
    endtask : body

endclass : if_id_sequence