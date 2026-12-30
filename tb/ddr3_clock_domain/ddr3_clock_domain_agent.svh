class ddr3_clock_domain_agent extends uvm_agent;
    `uvm_component_utils(ddr3_clock_domain_agent)

    ddr3_clock_domain_driver m_driver;
    ddr3_clock_domain_monitor m_monitor;
    ddr3_clock_domain_sequencer m_sequencer;
    ddr3_clock_domain_coverage m_coverage;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new 

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if(get_is_active()) begin
            m_sequencer = ddr3_clock_domain_sequencer::type_id::create("m_sequencer", this);
            m_driver = ddr3_clock_domain_driver::type_id::create("m_driver", this);
        end

        m_monitor = ddr3_clock_domain_monitor::type_id::create("m_monitor", this);
        m_coverage = ddr3_clock_domain_coverage::type_id::create("m_coverage", this);
    endfunction : build_phase

    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        if(get_is_active())
            m_driver.seq_item_port.connect(m_sequencer.seq_item_export);

        m_monitor.mon_analysis_port.connect(m_coverage.analysis_export);
    endfunction : connect_phase

endclass : ddr3_clock_domain_agent

// uvm_config_db #(uvm_active_passive_enum)::set(this, "path_to_agent", "is_active", UVM_PASSIVE);