class id_ex_sequence extends uvm_sequence #(id_ex_item);
    `uvm_object_utils(id_ex_sequence)

    function new(string name = "id_ex_sequence");
        super.new(name);
    endfunction : new

    virtual task body();
        repeat (50) begin
            req = id_ex_item::type_id::create("req");
            start_item(req);
            if (!req.randomize())
                `uvm_fatal("ID_EX_RAND", "Could not randomize ID_EX item")
            finish_item(req);
        end
    endtask : body

endclass : id_ex_sequence