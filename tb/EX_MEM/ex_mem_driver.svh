class ex_mem_driver extends uvm_driver #(ex_mem_item);
    `uvm_component_utils(ex_mem_driver)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual ex_mem_if.TEST vif;

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if(!uvm_config_db #(virtual ex_mem_if.TEST)::get(this, "", "vif", vif)) begin
            `uvm_fatal(get_type_name(), "Didn't get handle to virtual interface ex_mem_if")
        end
    endfunction : build_phase

    virtual task run_phase(uvm_phase phase);
        ex_mem_item tr;

        forever begin
            seq_item_port.get_next_item(tr);

            @(vif.ex_mem_cb);
            vif.ex_mem_cb.enable <= tr.enable;
            vif.ex_mem_cb.Instr_E <= tr.Instr_E;
            vif.ex_mem_cb.Imm_E <= tr.Imm_E;
            vif.ex_mem_cb.ALU_E <= tr.ALU_E;
            vif.ex_mem_cb.MUL_E <= tr.MUL_E;
            vif.ex_mem_cb.RS2_E <= tr.RS2_E;
            vif.ex_mem_cb.PC_Plus_4_E <= tr.PC_Plus_4_E;
            vif.ex_mem_cb.REG_MUX_E <= tr.REG_MUX_E;
            vif.ex_mem_cb.REG_EN_E <= tr.REG_EN_E;
            vif.ex_mem_cb.WE_E <= tr.WE_E;
            vif.ex_mem_cb.SZ_E <= tr.SZ_E;
            vif.ex_mem_cb.NUM_BYTES_E <= tr.NUM_BYTES_E;

            @(vif.ex_mem_cb);

            seq_item_port.item_done();

        end
        
    endtask : run_phase

endclass : ex_mem_driver