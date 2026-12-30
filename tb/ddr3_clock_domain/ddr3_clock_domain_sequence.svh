class ddr3_clock_domain_sequence extends uvm_sequence #(ddr3_clock_domain_item);
    `uvm_object_utils(ddr3_clock_domain_sequence)

    function new(string name = "ddr3_clock_domain_sequence");
        super.new(name);
    endfunction : new

    virtual task body();
        // Exercise sustained traffic and wraparound before random resets.
        repeat (100) begin
            req = ddr3_clock_domain_item::type_id::create("req");
            start_item(req);
            if (!req.randomize() with {cpu_reset_n == 1; ui_reset_n == 1;})
                `uvm_fatal("CDC_RAND", "Could not randomize traffic")
            finish_item(req);
        end
        repeat (400) begin
            req = ddr3_clock_domain_item::type_id::create("req");
            start_item(req);
            if (!req.randomize())
                `uvm_fatal("CDC_RAND", "Could not randomize traffic")
            finish_item(req);
        end
        req = ddr3_clock_domain_item::type_id::create("drain");
        start_item(req);
        req.drain = 1;
        finish_item(req);
    endtask : body
endclass : ddr3_clock_domain_sequence
