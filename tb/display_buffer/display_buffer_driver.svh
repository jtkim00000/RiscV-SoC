class display_buffer_driver extends uvm_driver #(display_buffer_item);
    `uvm_component_utils(display_buffer_driver)
    virtual display_buffer_if #(BUFFER_NX).TEST vif;
    function new(string name, uvm_component parent);
        super.new(name,parent);
    endfunction : new
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual display_buffer_if #(BUFFER_NX).TEST)::get(this,"","vif",vif))
            `uvm_fatal(get_type_name(),"Didn't get handle to display_buffer_if")
    endfunction : build_phase
    virtual task run_phase(uvm_phase phase);
        display_buffer_item tr;
        forever begin
            seq_item_port.get_next_item(tr);
            fork
                begin
                    @(vif.display_buffer_write_cb);
                    vif.display_buffer_write_cb.write_enable <= tr.write_enable;
                    vif.display_buffer_write_cb.write_bank <= tr.write_bank;
                    vif.display_buffer_write_cb.write_column <= tr.write_column;
                    vif.display_buffer_write_cb.write_data <= tr.write_data;
                    @(vif.display_buffer_write_cb);
                    vif.display_buffer_write_cb.write_enable <= 0;
                end
                begin
                    @(vif.display_buffer_read_cb);
                    vif.display_buffer_read_cb.read_enable <= tr.read_enable;
                    vif.display_buffer_read_cb.read_bank <= tr.read_bank;
                    vif.display_buffer_read_cb.read_column <= tr.read_column;
                    @(vif.display_buffer_read_cb);
                    vif.display_buffer_read_cb.read_enable <= 0;
                end
            join
            seq_item_port.item_done();
        end
    endtask : run_phase
endclass : display_buffer_driver
