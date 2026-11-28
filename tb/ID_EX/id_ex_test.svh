class id_ex_test extends uvm_test;
    `uvm_component_utils(id_ex_test)

    id_ex_env m_top_env;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        m_top_env = id_ex_env::type_id::create("m_top_env", this);
    endfunction : build_phase

    virtual function void end_of_elaboration_phase(uvm_phase phase);
        uvm_top.print_topology();
    endfunction : end_of_elaboration_phase

    virtual task run_phase(uvm_phase phase);
        id_ex_sequence m_seq = id_ex_sequence::type_id::create("m_seq", this);

        phase.raise_objection(this);
        m_seq.start(m_top_env.m_agent.m_sequencer);
        #21ns
        phase.drop_objection(this);
    endtask : run_phase

endclass : id_ex_test