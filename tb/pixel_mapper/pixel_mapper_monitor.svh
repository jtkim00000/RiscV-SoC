class pixel_mapper_monitor extends uvm_monitor;
    `uvm_component_utils(pixel_mapper_monitor)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual pixel_mapper_if #(64, 64).MONITOR vif;

    uvm_analysis_port #(pixel_mapper_item) mon_analysis_port;

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        mon_analysis_port = new("mon_analysis_port", this);

        if(!uvm_config_db #(virtual pixel_mapper_if #(64, 64).MONITOR)::get(this, "", "vif", vif)) begin
            `uvm_fatal(get_type_name(), "Didn't get handle to virtual interface pixel_mapper_if")
        end
    endfunction : build_phase

    virtual task run_phase(uvm_phase phase);
        pixel_mapper_item tr;

        if(vif == null)
            return;

        forever begin
            @(vif.pixel_mapper_cbm);
            tr = pixel_mapper_item::type_id::create("tr", this);

            tr.x_pix = vif.pixel_mapper_cbm.x_pix;
            tr.y_pix = vif.pixel_mapper_cbm.y_pix;
            tr.cell_valid = vif.pixel_mapper_cbm.cell_valid;
            tr.cell_address = vif.pixel_mapper_cbm.cell_address;

            mon_analysis_port.write(tr);
        end
    endtask : run_phase

endclass : pixel_mapper_monitor
