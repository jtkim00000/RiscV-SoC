class display_buffer_sequence extends uvm_sequence #(display_buffer_item);
    `uvm_object_utils(display_buffer_sequence)
    function new(string name="display_buffer_sequence");
        super.new(name);
    endfunction : new
    virtual task body();
        // Fill and read both banks, then use the same simple randomized traffic.
        for (int bank=0; bank<2; bank++) begin
            for (int column=0; column<BUFFER_NX; column++) begin
                req=display_buffer_item::type_id::create("req");
                start_item(req);
                if (!req.randomize() with {write_enable==1; read_enable==0;
                                          write_bank==local::bank; write_column==local::column;})
                    `uvm_fatal("BUFFER_RAND", "Could not randomize bank fill")
                finish_item(req);
            end
        end
        for (int bank=0; bank<2; bank++) begin
            for (int column=0; column<BUFFER_NX; column++) begin
                req=display_buffer_item::type_id::create("req");
                start_item(req);
                if (!req.randomize() with {write_enable==0; read_enable==1;
                                          read_bank==local::bank; read_column==local::column;})
                    `uvm_fatal("BUFFER_RAND", "Could not randomize bank readback")
                finish_item(req);
            end
        end
        repeat (500) begin
            req=display_buffer_item::type_id::create("req");
            start_item(req);
            if (!req.randomize()) `uvm_fatal("BUFFER_RAND", "Could not randomize traffic")
            finish_item(req);
        end
    endtask : body
endclass : display_buffer_sequence
