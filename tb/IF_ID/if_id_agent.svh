class if_id_agent extends uvm_agent;
    `uvm_component_utils(if_id_agent)

    if_id_driver m_driver;
    if_id_monitor m_monitor;
    if_id_sequencer m_sequencer;
    if_id_coverage m_coverage;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new 

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if(get_is_active()) begin
            m_sequencer = if_id_sequencer::type_id::create("m_sequencer", this);
            m_driver = if_id_driver::type_id::create("m_driver", this);
        end

        m_monitor = if_id_monitor::type_id::create("m_monitor", this);
        m_coverage = if_id_coverage::type_id::create("m_coverage", this);
    endfunction : build_phase

    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        if(get_is_active())
            m_driver.seq_item_port.connect(m_sequencer.seq_item_export);

        m_monitor.mon_analysis_port.connect(m_coverage.analysis_export);
    endfunction : connect_phase

endclass : if_id_agent

// uvm_config_db #(uvm_active_passive_enum)::set(this, "path_to_agent", "is_active", UVM_PASSIVE);