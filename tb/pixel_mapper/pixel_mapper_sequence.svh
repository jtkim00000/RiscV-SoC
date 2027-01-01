class pixel_mapper_sequence extends uvm_sequence #(pixel_mapper_item);
    `uvm_object_utils(pixel_mapper_sequence)

    function new(string name = "pixel_mapper_sequence");
        super.new(name);
    endfunction : new

    virtual task body();
        repeat (500) begin
            req = pixel_mapper_item::type_id::create("req");
            start_item(req);
            if (!req.randomize())
                `uvm_fatal("pixel_mapper_RAND", "Could not randomize pixel_mapper item")
            finish_item(req);
        end
    endtask : body

endclass : pixel_mapper_sequence
