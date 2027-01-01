class pixel_mapper_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(pixel_mapper_scoreboard)

    uvm_analysis_imp #(pixel_mapper_item, pixel_mapper_scoreboard) ap_imp;

    localparam int NX = 64;
    localparam int NY = 64;
    localparam int ADDR_WIDTH = $clog2(NX * NY);
    localparam int SCALE = 7;
    localparam int X_OFFSET = 96;
    localparam int Y_OFFSET = 16;

    logic expected_cell_valid;
    logic [ADDR_WIDTH-1:0] expected_cell_address;
    int unsigned check_count = 0;
    int unsigned result_count = 0;
    int unsigned mismatch_count = 0;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    function automatic logic calculate_cell_valid(
        input logic [9:0] x_pix,
        input logic [9:0] y_pix
    );
        return (x_pix >= 96) && (x_pix <= 543)
            && (y_pix >= 16) && (y_pix <= 463);
    endfunction : calculate_cell_valid

    function automatic logic [ADDR_WIDTH-1:0] calculate_cell_address(
        input logic [9:0] x_pix,
        input logic [9:0] y_pix
    );
        int unsigned column;
        int unsigned row;

        if (!calculate_cell_valid(x_pix, y_pix))
            return '0;

        column = (int'(x_pix) - X_OFFSET) / SCALE;
        row = (int'(y_pix) - Y_OFFSET) / SCALE;
        return row * NX + column;
    endfunction : calculate_cell_address

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_imp = new("ap_imp", this);
        if (pixel_mapper_item#()::NX != NX || pixel_mapper_item#()::NY != NY)
            `uvm_fatal("PIXEL_GRID_SIZE", "This scoreboard is configured for a 64x64 grid")
    endfunction : build_phase

    virtual function void write(pixel_mapper_item tr);
        // The DUT is combinational: compare against these same sampled coordinates.
        expected_cell_valid = calculate_cell_valid(tr.x_pix, tr.y_pix);
        expected_cell_address = calculate_cell_address(tr.x_pix, tr.y_pix);

        check_count++;
        if (tr.cell_valid !== expected_cell_valid) begin
            mismatch_count++;
            `uvm_error("PIXEL_CELL_VALID",
                $sformatf("x=%0d y=%0d actual=%b expected=%b",
                          tr.x_pix, tr.y_pix, tr.cell_valid, expected_cell_valid))
        end

        check_count++;
        if (tr.cell_address !== expected_cell_address) begin
            mismatch_count++;
            `uvm_error("PIXEL_ADDRESS",
                $sformatf("x=%0d y=%0d actual=%0d expected=%0d",
                          tr.x_pix, tr.y_pix, tr.cell_address, expected_cell_address))
        end

        if (expected_cell_valid && tr.cell_valid)
            result_count++;
    endfunction : write

    virtual function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("pixel_mapper_SUMMARY",
            $sformatf("Checks: %0d, results: %0d, mismatches: %0d", check_count, result_count, mismatch_count), UVM_LOW)
        if (check_count == 0)
            `uvm_error("pixel_mapper_NO_CHECKS", "No pixel_mapper results were checked")
        if (result_count == 0)
            `uvm_error("pixel_mapper_NO_VALID_CELLS", "No coordinates inside the image were checked")
    endfunction : report_phase

endclass : pixel_mapper_scoreboard
