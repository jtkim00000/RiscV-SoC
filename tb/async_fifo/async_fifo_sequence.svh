class async_fifo_sequence extends uvm_sequence #(async_fifo_item);
    `uvm_object_utils(async_fifo_sequence)
    function new(string name="async_fifo_sequence"); super.new(name); endfunction
    task cycles(int n, bit wr_reset, bit rd_reset, bit valid, bit ready);
        repeat(n) begin
            req=async_fifo_item::type_id::create("req"); start_item(req);
            if(!req.randomize()) `uvm_fatal("FIFO_RAND","Randomization failed")
            req.write_reset_n=wr_reset; req.read_reset_n=rd_reset;
            req.write_valid=valid; req.read_ready=ready; finish_item(req);
        end
    endtask
    task body();
        cycles(3,0,0,0,0);
        cycles(50,1,1,1,0); // Fill and hold full.
        cycles(50,1,1,0,1); // Drain and remain empty.
        cycles(200,1,1,1,1); // Sustained traffic and repeated pointer wrap.
        cycles(20,1,1,1,0);
        cycles(3,0,1,0,0); // Write-side-only reset discards queued data.
        cycles(40,1,1,1,1);
        cycles(20,1,1,1,0);
        cycles(3,1,0,0,0); // Read-side-only reset also flushes both sides.
        repeat(500) begin
            req=async_fifo_item::type_id::create("req"); start_item(req);
            if(!req.randomize()) `uvm_fatal("FIFO_RAND","Randomization failed")
            finish_item(req);
        end
        req=async_fifo_item::type_id::create("drain"); start_item(req);
        req.drain=1; finish_item(req);
    endtask
endclass
