class async_fifo_monitor extends uvm_monitor;
    `uvm_component_utils(async_fifo_monitor)
    virtual async_fifo_if #(DATA_WIDTH).MONITOR vif;
    uvm_analysis_port #(async_fifo_item) mon_analysis_port;
    function new(string name,uvm_component parent);super.new(name,parent);endfunction
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);mon_analysis_port=new("mon_analysis_port",this);
        if(!uvm_config_db#(virtual async_fifo_if #(DATA_WIDTH).MONITOR)::get(this,"","vif",vif))
            `uvm_fatal("FIFO_VIF","Missing interface")
    endfunction
    task run_phase(uvm_phase phase);
        fork
            forever begin
                async_fifo_item tr;
                @(vif.async_fifo_write_cbm);
                tr=async_fifo_item::type_id::create("write_sample");tr.write_sample=1;
                tr.write_reset_n=vif.async_fifo_write_cbm.write_reset_n;
                tr.read_reset_n=vif.async_fifo_write_cbm.read_reset_n;
                tr.write_valid=vif.async_fifo_write_cbm.write_valid;
                tr.write_ready=vif.async_fifo_write_cbm.write_ready;
                tr.write_data=vif.async_fifo_write_cbm.write_data;
                mon_analysis_port.write(tr);
            end
            forever begin
                async_fifo_item tr;
                @(vif.async_fifo_read_cbm);
                tr=async_fifo_item::type_id::create("read_sample");tr.write_sample=0;
                tr.write_reset_n=vif.async_fifo_read_cbm.write_reset_n;
                tr.read_reset_n=vif.async_fifo_read_cbm.read_reset_n;
                tr.read_valid=vif.async_fifo_read_cbm.read_valid;
                tr.read_ready=vif.async_fifo_read_cbm.read_ready;
                tr.read_data=vif.async_fifo_read_cbm.read_data;
                mon_analysis_port.write(tr);
            end
        join
    endtask
endclass
