class display_row_reader_coverage extends uvm_subscriber #(display_row_reader_item);
    `uvm_component_utils(display_row_reader_coverage)
    covergroup cg_row with function sample(display_row_reader_item t);
        option.per_instance=1;
        cp_bank: coverpoint t.free_bank iff(t.free_valid && t.free_ready);
        cp_column: coverpoint t.write_column iff(t.write_enable) {
            bins first={0}; bins last={READER_NX-1}; bins middle={[1:READER_NX-2]};
        }
        cp_row: coverpoint t.row_number iff(t.row_valid && t.row_ready) {
            bins first={0}; bins last={READER_NY-1}; bins middle={[1:READER_NY-2]};
        }
        cp_response_error: coverpoint t.rsp_error iff(t.rsp_valid && t.rsp_ready);
        cp_request_ready: coverpoint t.req_ready iff(t.req_valid);
        cp_publish_ready: coverpoint t.row_ready iff(t.row_valid);
    endgroup
    function new(string name,uvm_component parent);
        super.new(name,parent); cg_row=new();
    endfunction : new
    virtual function void write(display_row_reader_item t);
        if(t.reset_n) cg_row.sample(t);
    endfunction : write
endclass : display_row_reader_coverage
