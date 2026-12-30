class if_id_monitor extends uvm_monitor;
    `uvm_component_utils(if_id_monitor)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual if_id_if.MONITOR vif;

    uvm_analysis_port #(if_id_item) mon_analysis_port;

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        mon_analysis_port = new("mon_analysis_port", this);

        if(!uvm_config_db #(virtual if_id_if.MONITOR)::get(this, "", "vif", vif)) begin
            `uvm_error(get_type_name(), "Didn't get handle to virtual interface if_id_if")
        end
    endfunction : build_phase

    virtual task run_phase(uvm_phase phase);
        if_id_item tr;

        if(vif == null)
            return;

        forever begin
            @(vif.if_id_cbm);

            tr = if_id_item::type_id::create("tr", this);
            tr.enable = vif.if_id_cbm.enable;

            tr.FLUSH_E = vif.if_id_cbm.FLUSH_E;
            tr.Instr_F = vif.if_id_cbm.Instr_F;
            tr.Instr_D = vif.if_id_cbm.Instr_D;
            tr.PC_F = vif.if_id_cbm.PC_F;
            tr.PC_D = vif.if_id_cbm.PC_D;
            tr.PC_Plus_4_F = vif.if_id_cbm.PC_Plus_4_F;
            tr.PC_Plus_4_D = vif.if_id_cbm.PC_Plus_4_D;

            mon_analysis_port.write(tr);
        end

    endtask : run_phase

endclass : if_id_monitor