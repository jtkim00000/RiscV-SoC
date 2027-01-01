class display_bank_controller_coverage extends uvm_subscriber #(display_bank_controller_item);
    `uvm_component_utils(display_bank_controller_coverage)
    covergroup cg_bank with function sample(display_bank_controller_item t);
        option.per_instance=1;
        cp_free_bank: coverpoint t.free_bank iff(t.free_valid && t.free_ready);
        cp_read_bank: coverpoint t.read_bank iff(t.read_enable);
        cp_free_ready: coverpoint t.free_ready iff(t.free_valid);
        cp_underflow: coverpoint t.underflow;
        cp_column: coverpoint t.read_column iff(t.read_enable) {
            bins first={0};bins last={BANK_NX-1};bins middle={[1:BANK_NX-2]};
        }
    endgroup
    function new(string name,uvm_component parent);
        super.new(name,parent);cg_bank=new();
    endfunction : new
    virtual function void write(display_bank_controller_item t);
        if(t.reset_n) cg_bank.sample(t);
    endfunction : write
endclass : display_bank_controller_coverage
