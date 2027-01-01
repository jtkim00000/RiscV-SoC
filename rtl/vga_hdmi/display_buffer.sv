module display_buffer #(
    parameter int NX = 64,
    parameter int COL_WIDTH = (NX > 1) ? $clog2(NX) : 1
) (display_buffer_if.DUT display_buffer_if);

    initial begin
        if (NX < 1 || COL_WIDTH < ((NX > 1) ? $clog2(NX) : 1))
            $fatal(1, "Invalid display buffer dimensions");
        if (display_buffer_if.NX != NX || display_buffer_if.COL_WIDTH != COL_WIDTH)
            $fatal(1, "Display buffer module and interface dimensions must match");
    end

    (* ram_style = "block" *)
    logic [31:0] memory [0:2*NX-1];

    always_ff @(posedge display_buffer_if.ui_clk) begin
        if (display_buffer_if.write_enable)
            memory[(display_buffer_if.write_bank ? NX : 0) + display_buffer_if.write_column] <= display_buffer_if.write_data;
    end

    always_ff @(posedge display_buffer_if.pixel_clk) begin
        if (display_buffer_if.read_enable)
            display_buffer_if.read_data <= memory[(display_buffer_if.read_bank ? NX : 0) + display_buffer_if.read_column];
    end

endmodule : display_buffer