class id_ex_monitor extends uvm_monitor;
    `uvm_component_utils(id_ex_monitor)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual id_ex_if.MONITOR vif;

    uvm_analysis_port #(id_ex_item) mon_analysis_port;

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        mon_analysis_port = new("mon_analysis_port", this);

        if(!uvm_config_db #(virtual id_ex_if.MONITOR)::get(this, "", "vif", vif)) begin
            `uvm_error(get_type_name(), "Didn't get handle to virtual interface id_ex_if")
        end
    endfunction : build_phase

    virtual task run_phase(uvm_phase phase);
        id_ex_item tr;

        if(vif == null)
            return;

        forever begin
            @(vif.id_ex_cbm);

            tr = id_ex_item::type_id::create("tr", this);
            tr.enable = vif.id_ex_cbm.enable;

            tr.FLUSH_E = vif.id_ex_cbm.FLUSH_E;
            tr.PC_D = vif.id_ex_cbm.PC_D;
            tr.Instr_D = vif.id_ex_cbm.Instr_D;
            tr.Imm_D = vif.id_ex_cbm.Imm_D;
            tr.RS1_D = vif.id_ex_cbm.RS1_D;
            tr.RS2_D = vif.id_ex_cbm.RS2_D;
            tr.PC_Plus_4_D = vif.id_ex_cbm.PC_Plus_4_D;
            tr.REG_MUX_D = vif.id_ex_cbm.REG_MUX_D;
            tr.REG_EN_D = vif.id_ex_cbm.REG_EN_D;
            tr.WE_D = vif.id_ex_cbm.WE_D;
            tr.SZ_D = vif.id_ex_cbm.SZ_D;
            tr.NUM_BYTES_D = vif.id_ex_cbm.NUM_BYTES_D;
            tr.JUMP_D = vif.id_ex_cbm.JUMP_D;
            tr.JALR_D = vif.id_ex_cbm.JALR_D;
            tr.ALU_SEL_D = vif.id_ex_cbm.ALU_SEL_D;
            tr.ALUMUX1_D = vif.id_ex_cbm.ALUMUX1_D;
            tr.ALUMUX2_D = vif.id_ex_cbm.ALUMUX2_D;
            tr.BR_EN_D = vif.id_ex_cbm.BR_EN_D;
            tr.MUL_SEL_D = vif.id_ex_cbm.MUL_SEL_D;
            tr.PC_E = vif.id_ex_cbm.PC_E;
            tr.Instr_E = vif.id_ex_cbm.Instr_E;
            tr.Imm_E = vif.id_ex_cbm.Imm_E;
            tr.RS1_E = vif.id_ex_cbm.RS1_E;
            tr.RS2_E = vif.id_ex_cbm.RS2_E;
            tr.PC_Plus_4_E = vif.id_ex_cbm.PC_Plus_4_E;
            tr.REG_MUX_E = vif.id_ex_cbm.REG_MUX_E;
            tr.REG_EN_E = vif.id_ex_cbm.REG_EN_E;
            tr.WE_E = vif.id_ex_cbm.WE_E;
            tr.SZ_E = vif.id_ex_cbm.SZ_E;
            tr.NUM_BYTES_E = vif.id_ex_cbm.NUM_BYTES_E;
            tr.JUMP_E = vif.id_ex_cbm.JUMP_E;
            tr.JALR_E = vif.id_ex_cbm.JALR_E;
            tr.ALU_SEL_E = vif.id_ex_cbm.ALU_SEL_E;
            tr.ALUMUX1_E = vif.id_ex_cbm.ALUMUX1_E;
            tr.ALUMUX2_E = vif.id_ex_cbm.ALUMUX2_E;
            tr.BR_EN_E = vif.id_ex_cbm.BR_EN_E;
            tr.MUL_SEL_E = vif.id_ex_cbm.MUL_SEL_E;

            mon_analysis_port.write(tr);
        end

    endtask : run_phase

endclass : id_ex_monitor