class forward_monitor extends uvm_monitor;
    `uvm_component_utils(forward_monitor)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual forwarding_unit_if.MONITOR vif;

    uvm_analysis_port #(forward_item) mon_analysis_port;

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        mon_analysis_port = new("mon_analysis_port", this);

        if(!uvm_config_db #(virtual forwarding_unit_if.MONITOR)::get(this, "", "vif", vif))
            `uvm_error(get_type_name(), "Didn't get handle to virtual interface forward_if");
    endfunction : build_phase

    virtual task run_phase(uvm_phase phase);
        forward_item tr;

        if(vif == null)
            return;

        forever begin
            @(vif.forward_cbm);

            tr = forward_item::type_id::create("tr", this);

            tr.Instr_E = vif.forward_cbm.Instr_E;
            tr.Instr_M = vif.forward_cbm.Instr_M;
            tr.Instr_W = vif.forward_cbm.Instr_W;
            tr.REG_EN_M = vif.forward_cbm.REG_EN_M;
            tr.REG_EN_W = vif.forward_cbm.REG_EN_W;
            tr.RS1_MUX = vif.forward_cbm.RS1_MUX;
            tr.RS2_MUX = vif.forward_cbm.RS2_MUX;

            mon_analysis_port.write(tr);
        end

    endtask : run_phase

endclass : forward_monitor