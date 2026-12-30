class mem_wb_driver extends uvm_driver #(mem_wb_item);
    `uvm_component_utils(mem_wb_driver)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual mem_wb_if.TEST vif;

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db #(virtual mem_wb_if.TEST)::get(this, "", "vif", vif)) begin
            `uvm_fatal(get_type_name(), "Didn't get handle to virtual interface mem_wb_if")
        end
    endfunction : build_phase

    virtual task run_phase(uvm_phase phase);
        mem_wb_item tr;

        forever begin
            seq_item_port.get_next_item(tr);

            @(vif.mem_wb_cb);
            vif.mem_wb_cb.enable <= tr.enable;
            vif.mem_wb_cb.Instr_M <= tr.Instr_M;
            vif.mem_wb_cb.Imm_M <= tr.Imm_M;
            vif.mem_wb_cb.ALU_M <= tr.ALU_M;
            vif.mem_wb_cb.MEM_M <= tr.MEM_M;
            vif.mem_wb_cb.MUL_M <= tr.MUL_M;
            vif.mem_wb_cb.PC_Plus_4_M <= tr.PC_Plus_4_M;
            vif.mem_wb_cb.REG_MUX_M <= tr.REG_MUX_M;
            vif.mem_wb_cb.REG_EN_M <= tr.REG_EN_M;

            @(vif.mem_wb_cb);

            seq_item_port.item_done();

        end
        
    endtask : run_phase

endclass : mem_wb_driver