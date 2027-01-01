class display_buffer_coverage extends uvm_subscriber #(display_buffer_item);
    `uvm_component_utils(display_buffer_coverage)
    covergroup cg_write with function sample(display_buffer_item t);
        option.per_instance=1;
        cp_enable: coverpoint t.write_enable;
        cp_bank: coverpoint t.write_bank iff(t.write_enable);
        cp_column: coverpoint t.write_column iff(t.write_enable) {
            bins first={0}; bins last={BUFFER_NX-1}; bins middle={[1:BUFFER_NX-2]};
        }
    endgroup
    covergroup cg_read with function sample(display_buffer_item t);
        option.per_instance=1;
        cp_enable: coverpoint t.read_enable;
        cp_bank: coverpoint t.read_bank iff(t.read_enable);
        cp_column: coverpoint t.read_column iff(t.read_enable) {
            bins first={0}; bins last={BUFFER_NX-1}; bins middle={[1:BUFFER_NX-2]};
        }
    endgroup
    function new(string name,uvm_component parent);
        super.new(name,parent);
        cg_write=new(); cg_read=new();
    endfunction : new
    virtual function void write(display_buffer_item t);
        if(t.read_sample) cg_read.sample(t);
        else cg_write.sample(t);
    endfunction : write
endclass : display_buffer_coverage
