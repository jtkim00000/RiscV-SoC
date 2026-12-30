class mem_wb_monitor extends uvm_monitor;
    `uvm_component_utils(mem_wb_monitor)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual mem_wb_if.MONITOR vif;

    uvm_analysis_port #(mem_wb_item) mon_analysis_port;

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        mon_analysis_port = new("mon_analysis_port", this);

        if(!uvm_config_db #(virtual mem_wb_if.MONITOR)::get(this, "", "vif", vif)) begin
            `uvm_error(get_type_name(), "Didn't get handle to virtual interface mem_wb_if")
        end
    endfunction : build_phase

    virtual task run_phase(uvm_phase phase);
        mem_wb_item tr;

        if(vif == null)
            return;

        forever begin
            @(vif.mem_wb_cbm);

            tr = mem_wb_item::type_id::create("tr", this);
            tr.enable = vif.mem_wb_cbm.enable;

            tr.Instr_M = vif.mem_wb_cbm.Instr_M;
            tr.Imm_M = vif.mem_wb_cbm.Imm_M;
            tr.ALU_M = vif.mem_wb_cbm.ALU_M;
            tr.MEM_M = vif.mem_wb_cbm.MEM_M;
            tr.MUL_M = vif.mem_wb_cbm.MUL_M;
            tr.PC_Plus_4_M = vif.mem_wb_cbm.PC_Plus_4_M;
            tr.REG_MUX_M = vif.mem_wb_cbm.REG_MUX_M;
            tr.REG_EN_M = vif.mem_wb_cbm.REG_EN_M;
            tr.Instr_W = vif.mem_wb_cbm.Instr_W;
            tr.Imm_W = vif.mem_wb_cbm.Imm_W;
            tr.ALU_W = vif.mem_wb_cbm.ALU_W;
            tr.MEM_W = vif.mem_wb_cbm.MEM_W;
            tr.MUL_W = vif.mem_wb_cbm.MUL_W;
            tr.PC_Plus_4_W = vif.mem_wb_cbm.PC_Plus_4_W;
            tr.REG_MUX_W = vif.mem_wb_cbm.REG_MUX_W;
            tr.REG_EN_W = vif.mem_wb_cbm.REG_EN_W;

            mon_analysis_port.write(tr);
        end

    endtask : run_phase

endclass : mem_wb_monitor