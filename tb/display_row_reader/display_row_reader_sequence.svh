class display_row_reader_sequence extends uvm_sequence #(display_row_reader_item);
    `uvm_object_utils(display_row_reader_sequence)
    function new(string name="display_row_reader_sequence");
        super.new(name);
    endfunction : new
    virtual task body();
        // Consecutive rows exercise frame wrapping and frame-base retention.
        repeat (2*READER_NY+2) begin
            req=display_row_reader_item::type_id::create("req");
            start_item(req);
            if(!req.randomize() with {reset_n==1; inject_error==0;})
                `uvm_fatal("ROW_RAND","Could not randomize a row")
            finish_item(req);
        end
        // Reset between injected DDR errors, allowing ordinary error recovery.
        repeat (10) begin
            req=display_row_reader_item::type_id::create("reset");
            start_item(req);
            if(!req.randomize() with {reset_n==0;}) `uvm_fatal("ROW_RAND","Reset randomization failed")
            finish_item(req);
            req=display_row_reader_item::type_id::create("error_row");
            start_item(req);
            if(!req.randomize() with {reset_n==1; inject_error==1;}) `uvm_fatal("ROW_RAND","Error randomization failed")
            finish_item(req);
        end
        req=display_row_reader_item::type_id::create("reset");
        start_item(req);
        if(!req.randomize() with {reset_n==0;}) `uvm_fatal("ROW_RAND","Reset randomization failed")
        finish_item(req);
        req=display_row_reader_item::type_id::create("recovered_row");
        start_item(req);
        if(!req.randomize() with {reset_n==1; inject_error==0;}) `uvm_fatal("ROW_RAND","Recovery randomization failed")
        finish_item(req);
    endtask : body
endclass : display_row_reader_sequence
