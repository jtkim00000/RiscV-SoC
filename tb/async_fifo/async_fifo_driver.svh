class async_fifo_driver extends uvm_driver #(async_fifo_item);
    `uvm_component_utils(async_fifo_driver)
    virtual async_fifo_if #(DATA_WIDTH).TEST vif;
    int unsigned depth=2;
    function new(string name,uvm_component parent);super.new(name,parent);endfunction
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db#(virtual async_fifo_if #(DATA_WIDTH).TEST)::get(this,"","vif",vif))
            `uvm_fatal("FIFO_VIF","Missing interface")
        void'(uvm_config_db#(int unsigned)::get(this,"","depth",depth));
    endfunction
    task run_phase(uvm_phase phase);
        async_fifo_item tr;
        forever begin
            seq_item_port.get_next_item(tr);
            fork
                begin
                    @(vif.async_fifo_write_cb);
                    vif.async_fifo_write_cb.write_reset_n <= tr.drain ? 1 : tr.write_reset_n;
                    if(tr.drain) begin
                        while(vif.async_fifo_write_cbm.write_valid && !vif.async_fifo_write_cbm.write_ready)
                            @(vif.async_fifo_write_cb);
                        vif.async_fifo_write_cb.write_valid<=0;
                    end else if(!tr.write_reset_n || !vif.async_fifo_write_cbm.write_valid || vif.async_fifo_write_cbm.write_ready) begin
                        vif.async_fifo_write_cb.write_valid<=tr.write_reset_n && tr.write_valid;
                        vif.async_fifo_write_cb.write_data<=tr.write_data;
                    end
                    @(vif.async_fifo_write_cb);
                end
                begin
                    @(vif.async_fifo_read_cb);
                    vif.async_fifo_read_cb.read_reset_n<=tr.drain ? 1 : tr.read_reset_n;
                    vif.async_fifo_read_cb.read_ready<=tr.drain ? 1 : tr.read_ready;
                    @(vif.async_fifo_read_cb);
                end
            join
            if(tr.drain) begin
                repeat(4*depth+12) @(vif.async_fifo_write_cb);
                repeat(4*depth+12) @(vif.async_fifo_read_cb);
            end
            seq_item_port.item_done();
        end
    endtask
endclass
