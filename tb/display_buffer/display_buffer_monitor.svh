class display_buffer_monitor extends uvm_monitor;
    `uvm_component_utils(display_buffer_monitor)
    virtual display_buffer_if #(BUFFER_NX).MONITOR vif;
    uvm_analysis_port #(display_buffer_item) mon_analysis_port;
    function new(string name, uvm_component parent);
        super.new(name,parent);
    endfunction : new
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        mon_analysis_port=new("mon_analysis_port",this);
        if (!uvm_config_db#(virtual display_buffer_if #(BUFFER_NX).MONITOR)::get(this,"","vif",vif))
            `uvm_fatal(get_type_name(),"Didn't get handle to display_buffer_if")
    endfunction : build_phase
    virtual task run_phase(uvm_phase phase);
        fork
            forever begin
                display_buffer_item tr;
                @(vif.display_buffer_write_cbm);
                tr=display_buffer_item::type_id::create("tr",this);
                tr.read_sample=0;
                tr.write_enable=vif.display_buffer_write_cbm.write_enable;
                tr.write_bank=vif.display_buffer_write_cbm.write_bank;
                tr.write_column=vif.display_buffer_write_cbm.write_column;
                tr.write_data=vif.display_buffer_write_cbm.write_data;
                mon_analysis_port.write(tr);
            end
            forever begin
                display_buffer_item tr;
                @(vif.display_buffer_read_cbm);
                tr=display_buffer_item::type_id::create("tr",this);
                tr.read_sample=1;
                tr.read_enable=vif.display_buffer_read_cbm.read_enable;
                tr.read_bank=vif.display_buffer_read_cbm.read_bank;
                tr.read_column=vif.display_buffer_read_cbm.read_column;
                tr.read_data=vif.display_buffer_read_cbm.read_data;
                mon_analysis_port.write(tr);
            end
        join
    endtask : run_phase
endclass : display_buffer_monitor
