class stall_monitor extends uvm_monitor;
    `uvm_component_utils(stall_monitor)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual stalling_unit_if.MONITOR vif;

    uvm_analysis_port #(stall_item) mon_analysis_port;

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        mon_analysis_port = new("mon_analysis_port", this);

        if(!uvm_config_db #(virtual stalling_unit_if.MONITOR)::get(this, "", "vif", vif))
            `uvm_error(get_type_name(), "Didn't get handle to virtual interface stall_if");
    endfunction : build_phase

    virtual task run_phase(uvm_phase phase);
        stall_item tr;

        if(vif == null)
            return;

        forever begin
            @(vif.stall_cbm);

            tr = stall_item::type_id::create("tr", this);

            tr.Instr_F = vif.stall_cbm.Instr_F;
            tr.Instr_D = vif.stall_cbm.Instr_D;
            tr.Instr_MUX = vif.stall_cbm.Instr_MUX;

            mon_analysis_port.write(tr);
        end

    endtask : run_phase

endclass : stall_monitor