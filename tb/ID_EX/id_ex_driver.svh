class id_ex_driver extends uvm_driver #(id_ex_item);
    `uvm_component_utils(id_ex_driver)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual id_ex_if.TEST vif;

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db #(virtual id_ex_if.TEST)::get(this, "", "vif", vif)) begin
            `uvm_fatal(get_type_name(), "Didn't get handle to virtual interface id_ex_if")
        end
    endfunction : build_phase

    virtual task run_phase(uvm_phase phase);
        id_ex_item tr;

        forever begin
            seq_item_port.get_next_item(tr);

            @(vif.id_ex_cb);
            vif.id_ex_cb.enable <= tr.enable;
            vif.id_ex_cb.FLUSH_E <= tr.FLUSH_E;
            vif.id_ex_cb.PC_D <= tr.PC_D;
            vif.id_ex_cb.Instr_D <= tr.Instr_D;
            vif.id_ex_cb.Imm_D <= tr.Imm_D;
            vif.id_ex_cb.RS1_D <= tr.RS1_D;
            vif.id_ex_cb.RS2_D <= tr.RS2_D;
            vif.id_ex_cb.PC_Plus_4_D <= tr.PC_Plus_4_D;
            vif.id_ex_cb.REG_MUX_D <= tr.REG_MUX_D;
            vif.id_ex_cb.REG_EN_D <= tr.REG_EN_D;
            vif.id_ex_cb.WE_D <= tr.WE_D;
            vif.id_ex_cb.SZ_D <= tr.SZ_D;
            vif.id_ex_cb.NUM_BYTES_D <= tr.NUM_BYTES_D;
            vif.id_ex_cb.JUMP_D <= tr.JUMP_D;
            vif.id_ex_cb.JALR_D <= tr.JALR_D;
            vif.id_ex_cb.ALU_SEL_D <= tr.ALU_SEL_D;
            vif.id_ex_cb.ALUMUX1_D <= tr.ALUMUX1_D;
            vif.id_ex_cb.ALUMUX2_D <= tr.ALUMUX2_D;
            vif.id_ex_cb.BR_EN_D <= tr.BR_EN_D;
            vif.id_ex_cb.MUL_SEL_D <= tr.MUL_SEL_D;

            @(vif.id_ex_cb);

            seq_item_port.item_done();

        end
        
    endtask : run_phase

endclass : id_ex_driver