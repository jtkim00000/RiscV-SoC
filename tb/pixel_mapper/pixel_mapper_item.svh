class pixel_mapper_item #(
    parameter int NX = 64,
    parameter int NY = 64,
    parameter int ADDR_WIDTH = (NX * NY > 1) ? $clog2(NX * NY) : 1
) extends uvm_sequence_item;

    rand logic [9:0] x_pix;
    rand logic [9:0] y_pix;

    logic cell_valid;
    logic [ADDR_WIDTH-1:0] cell_address;

    // Keep the sequence as repeated randomization while emphasizing the
    // 64x64 image edges and the transition into video blanking.
    constraint dist_x_pix_c {
        x_pix dist {
            [0:1023] :/ 50,
            95 := 10,
            96 := 10,
            102 := 5,
            103 := 5,
            543 := 10,
            544 := 10,
            639 := 5,
            640 := 5
        };
    }

    constraint dist_y_pix_c {
        y_pix dist {
            [0:1023] :/ 50,
            15 := 10,
            16 := 10,
            22 := 5,
            23 := 5,
            463 := 10,
            464 := 10,
            479 := 5,
            480 := 5
        };
    }

    `uvm_object_param_utils_begin(pixel_mapper_item #(NX, NY, ADDR_WIDTH))
        `uvm_field_int(x_pix, UVM_ALL_ON)
        `uvm_field_int(y_pix, UVM_ALL_ON)
        `uvm_field_int(cell_valid, UVM_ALL_ON)
        `uvm_field_int(cell_address, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "pixel_mapper_item");
        super.new(name);
    endfunction

endclass : pixel_mapper_item
