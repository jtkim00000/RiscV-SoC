class pixel_mapper_driver extends uvm_driver #(pixel_mapper_item);
    `uvm_component_utils(pixel_mapper_driver)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual pixel_mapper_if #(64, 64).TEST vif;

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db #(virtual pixel_mapper_if #(64, 64).TEST)::get(this, "", "vif", vif)) begin
            `uvm_fatal(get_type_name(), "Didn't get handle to virtual interface pixel_mapper_if")
        end
    endfunction : build_phase

    virtual task run_phase(uvm_phase phase);
        pixel_mapper_item tr;

        forever begin
            seq_item_port.get_next_item(tr);

            @(vif.pixel_mapper_cb);
            vif.pixel_mapper_cb.x_pix <= tr.x_pix;
            vif.pixel_mapper_cb.y_pix <= tr.y_pix;

            // Hold the coordinates through a monitor sample.
            @(vif.pixel_mapper_cb);
            seq_item_port.item_done();
        end
    endtask : run_phase

endclass : pixel_mapper_driver
