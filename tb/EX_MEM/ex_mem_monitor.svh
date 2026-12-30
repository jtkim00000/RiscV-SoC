class ex_mem_monitor extends uvm_monitor;
    `uvm_component_utils(ex_mem_monitor)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual ex_mem_if.MONITOR vif;

    uvm_analysis_port #(ex_mem_item) mon_analysis_port;

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        mon_analysis_port = new("mon_analysis_port", this);

        if(!uvm_config_db #(virtual ex_mem_if.MONITOR)::get(this, "", "vif", vif)) begin
            `uvm_error(get_type_name(), "Didn't get handle to virtual interface ex_mem_if")
        end
    endfunction : build_phase

    virtual task run_phase(uvm_phase phase);
        ex_mem_item tr;

        if(vif == null)
            return;

        forever begin
            @(vif.ex_mem_cbm);

            tr = ex_mem_item::type_id::create("tr", this);
            tr.enable = vif.ex_mem_cbm.enable;

            tr.Instr_E = vif.ex_mem_cbm.Instr_E;
            tr.Imm_E = vif.ex_mem_cbm.Imm_E;
            tr.ALU_E = vif.ex_mem_cbm.ALU_E;
            tr.MUL_E = vif.ex_mem_cbm.MUL_E;
            tr.RS2_E = vif.ex_mem_cbm.RS2_E;
            tr.PC_Plus_4_E = vif.ex_mem_cbm.PC_Plus_4_E;
            tr.REG_MUX_E = vif.ex_mem_cbm.REG_MUX_E;
            tr.REG_EN_E = vif.ex_mem_cbm.REG_EN_E;
            tr.WE_E = vif.ex_mem_cbm.WE_E;
            tr.SZ_E = vif.ex_mem_cbm.SZ_E;
            tr.NUM_BYTES_E = vif.ex_mem_cbm.NUM_BYTES_E;
            tr.Instr_M = vif.ex_mem_cbm.Instr_M;
            tr.Imm_M = vif.ex_mem_cbm.Imm_M;
            tr.ALU_M = vif.ex_mem_cbm.ALU_M;
            tr.MUL_M = vif.ex_mem_cbm.MUL_M;
            tr.RS2_M = vif.ex_mem_cbm.RS2_M;
            tr.PC_Plus_4_M = vif.ex_mem_cbm.PC_Plus_4_M;
            tr.REG_MUX_M = vif.ex_mem_cbm.REG_MUX_M;
            tr.REG_EN_M = vif.ex_mem_cbm.REG_EN_M;
            tr.WE_M = vif.ex_mem_cbm.WE_M;
            tr.SZ_M = vif.ex_mem_cbm.SZ_M;
            tr.NUM_BYTES_M = vif.ex_mem_cbm.NUM_BYTES_M;

            mon_analysis_port.write(tr);
        end

    endtask : run_phase

endclass : ex_mem_monitor