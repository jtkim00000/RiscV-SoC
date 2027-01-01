class pixel_mapper_coverage extends uvm_subscriber #(pixel_mapper_item);
    `uvm_component_utils(pixel_mapper_coverage)

    covergroup cg_pixel_mapper_transaction with function sample(pixel_mapper_item t);
        option.per_instance = 1;

        cp_cell_valid: coverpoint t.cell_valid {
            bins outside_image = {0};
            bins inside_image = {1};
        }
        cp_x_pix: coverpoint t.x_pix {
            bins before_image = {95};
            bins first_pixel = {96};
            bins last_pixel_first_cell = {102};
            bins first_pixel_second_cell = {103};
            bins last_pixel = {543};
            bins after_image = {544};
            bins blanking = {[640:1023]};
        }
        cp_y_pix: coverpoint t.y_pix {
            bins before_image = {15};
            bins first_pixel = {16};
            bins last_pixel_first_cell = {22};
            bins first_pixel_second_cell = {23};
            bins last_pixel = {463};
            bins after_image = {464};
            bins blanking = {[480:1023]};
        }
    endgroup : cg_pixel_mapper_transaction

    pixel_mapper_item trans;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        cg_pixel_mapper_transaction = new();
    endfunction : new

    virtual function void write(pixel_mapper_item t);
        cg_pixel_mapper_transaction.sample(t);
    endfunction : write

endclass : pixel_mapper_coverage
