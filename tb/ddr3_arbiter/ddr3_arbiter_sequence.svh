class ddr3_arbiter_sequence extends uvm_sequence #(ddr3_arbiter_item);
    `uvm_object_utils(ddr3_arbiter_sequence)
    function new(string name="ddr3_arbiter_sequence");super.new(name);endfunction
    task cycles(int n, bit reset_n, bit cpu_valid, bit display_valid,
                bit wrapper_ready, bit response_valid, bit cpu_ready, bit display_ready);
        repeat(n) begin
            req=ddr3_arbiter_item::type_id::create("req");start_item(req);
            if(!req.randomize()) `uvm_fatal("ARBITER_RAND","Randomization failed")
            req.reset_n=reset_n;
            req.cpu_req_valid=cpu_valid;req.display_req_valid=display_valid;
            req.req_ready=wrapper_ready;req.rsp_valid=response_valid;
            req.cpu_rsp_ready=cpu_ready;req.display_rsp_ready=display_ready;
            finish_item(req);
        end
    endtask
    task body();
        cycles(3,0,0,0,0,0,0,0);
        cycles(40,1,1,0,1,1,1,1); // CPU alone.
        cycles(40,1,0,0,1,1,1,1); // Drain held requests.
        cycles(40,1,0,1,1,1,1,1); // Display alone.
        cycles(40,1,0,0,1,1,1,1);
        cycles(300,1,1,1,1,1,1,1); // Repeated round-robin ties.
        cycles(40,1,1,1,0,1,1,1); // Wrapper request backpressure.
        cycles(40,1,1,1,1,0,1,1); // Delayed wrapper response.
        cycles(40,1,1,1,1,1,0,0); // Client response backpressure.
        cycles(40,1,1,1,1,1,1,0); // Only one client ready.
        cycles(40,1,1,1,1,1,0,1);
        cycles(40,1,1,1,1,1,1,1);
        // Reset with a saved request not yet sent.
        cycles(3,0,0,0,0,0,0,0);
        cycles(2,1,1,1,0,0,1,1);
        cycles(2,0,0,0,0,0,0,0);
        // Reset after submission, before response.
        cycles(4,1,1,1,1,0,1,1);
        cycles(2,0,0,0,0,0,0,0);
        repeat(1200) begin
            req=ddr3_arbiter_item::type_id::create("req");start_item(req);
            if(!req.randomize()) `uvm_fatal("ARBITER_RAND","Randomization failed")
            finish_item(req);
        end
        cycles(60,1,0,0,1,1,1,1);
    endtask
endclass : ddr3_arbiter_sequence
