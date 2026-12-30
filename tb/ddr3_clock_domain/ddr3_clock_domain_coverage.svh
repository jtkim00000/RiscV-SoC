class ddr3_clock_domain_coverage extends uvm_subscriber #(ddr3_clock_domain_item);
    `uvm_component_utils(ddr3_clock_domain_coverage)

    covergroup cg_cpu with function sample(ddr3_clock_domain_item t);
        option.per_instance = 1;
        cp_reset: coverpoint t.cpu_reset_n;
        cp_ready: coverpoint t.cpu_req_ready;
        cp_response: coverpoint t.cpu_rsp_valid;
        cp_calibration: coverpoint t.cpu_init_calib_complete;
        cp_write: coverpoint t.cpu_req_write iff (t.cpu_req_valid && t.cpu_req_ready);
        cp_mask: coverpoint t.cpu_req_wstrb iff (t.cpu_req_valid && t.cpu_req_ready);
    endgroup : cg_cpu

    covergroup cg_ddr with function sample(ddr3_clock_domain_item t);
        option.per_instance = 1;
        cp_reset: coverpoint t.ui_reset_n;
        cp_ready: coverpoint t.ddr_rsp_ready;
        cp_request: coverpoint t.ddr_req_valid;
        cp_error: coverpoint t.ddr_rsp_error iff (t.ddr_rsp_valid && t.ddr_rsp_ready);
    endgroup : cg_ddr

    function new(string name, uvm_component parent);
        super.new(name, parent);
        cg_cpu = new();
        cg_ddr = new();
    endfunction : new

    virtual function void write(ddr3_clock_domain_item t);
        if (t.cpu_sample) cg_cpu.sample(t);
        else cg_ddr.sample(t);
    endfunction : write
endclass : ddr3_clock_domain_coverage
