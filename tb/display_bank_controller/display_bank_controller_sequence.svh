class display_bank_controller_sequence extends uvm_sequence #(display_bank_controller_item);
    `uvm_object_utils(display_bank_controller_sequence)
    function new(string name="display_bank_controller_sequence");
        super.new(name);
    endfunction : new

    // One ordinary cycle item. The driver only applies these pin values.
    task send_cycle(bit reset_n=1,bit free_ready=0,bit row_valid=0,bit row_bank=0,
                    int row_number=0,bit cell_read_enable=0,int cell_column=-1,
                    bit row_prepare=0,int prepare_row=0,bit row_done=0);
        req=display_bank_controller_item::type_id::create("req");
        start_item(req);
        if(!req.randomize()) `uvm_fatal("BANK_RAND","Could not randomize item")
        req.reset_n=reset_n; req.free_ready=free_ready;
        req.row_valid=row_valid; req.row_bank=row_bank; req.row_number=row_number;
        req.cell_read_enable=cell_read_enable;
        if(cell_column>=0) req.cell_column=cell_column;
        req.row_prepare=row_prepare; req.prepare_row=prepare_row; req.row_done=row_done;
        finish_item(req);
    endtask
    task reset_controller();
        repeat(2) send_cycle(.reset_n(0));
        repeat(2) send_cycle();
        send_cycle(.free_ready(1)); // Initial bank 0.
        repeat(2) send_cycle();
        send_cycle(.free_ready(1)); // Initial bank 1.
        send_cycle();
    endtask
    task show_row(int row,bit bank,bit same_edge=0,bit startup_wait=0);
        if(same_edge)
            send_cycle(.row_valid(1),.row_bank(bank),.row_number(row),.row_prepare(1),.prepare_row(row));
        else begin
            send_cycle(.row_valid(1),.row_bank(bank),.row_number(row));
            repeat($urandom_range(1,3)) send_cycle(.cell_read_enable(1));
            if(startup_wait) send_cycle(.row_prepare(1),.prepare_row(BANK_NY-1));
            send_cycle(.row_prepare(1),.prepare_row(row));
        end
        send_cycle(.cell_read_enable(1),.cell_column(0));
        repeat(8) send_cycle(.cell_read_enable($urandom_range(0,1)));
        send_cycle(.cell_read_enable(1),.cell_column(BANK_NX-1),.row_done(1));
        repeat($urandom_range(1,4)) send_cycle();
        send_cycle(.free_ready(1));
        send_cycle();
    endtask
    virtual task body();
        reset_controller();
        for(int row=0;row<2*BANK_NY+2;row++)
            show_row(row%BANK_NY,$urandom_range(0,1),row%2,row==0);

        // Wrong completed-row descriptor.
        reset_controller();
        send_cycle(.row_valid(1),.row_bank(1),.row_number(1));
        repeat(4) send_cycle(.cell_read_enable(1),.free_ready(1));

        // Wrong preparation event after display has started.
        reset_controller(); show_row(0,0);
        send_cycle(.row_valid(1),.row_bank(1),.row_number(1));
        send_cycle(.row_prepare(1),.prepare_row(2));
        repeat(4) send_cycle(.cell_read_enable(1));

        // Expected row missing at its preparation deadline.
        reset_controller(); show_row(0,1);
        send_cycle(.row_prepare(1),.prepare_row(1));
        repeat(4) send_cycle(.cell_read_enable(1));

        // Missed deadline while the returned-bank FIFO is backpressured.
        reset_controller();
        send_cycle(.row_valid(1),.row_bank(1),.row_prepare(1));
        send_cycle(.cell_read_enable(1),.row_done(1));
        repeat(2) send_cycle();
        send_cycle(.row_prepare(1),.prepare_row(1));
        repeat(3) send_cycle();
        send_cycle(.free_ready(1));
        repeat(3) send_cycle(.cell_read_enable(1));

        // A new row begins before the current row was finished.
        reset_controller();
        send_cycle(.row_valid(1),.row_prepare(1));
        send_cycle(.cell_read_enable(1));
        send_cycle(.row_prepare(1),.prepare_row(1));
        repeat(3) send_cycle(.free_ready(1));

        // Reset while a pixel result is valid, then recover normally.
        reset_controller();
        send_cycle(.row_valid(1),.row_bank(1),.row_prepare(1));
        send_cycle(.cell_read_enable(1));
        reset_controller(); show_row(0,1);
    endtask : body
endclass : display_bank_controller_sequence
