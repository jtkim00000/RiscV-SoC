package display_row_reader_pkg;

    typedef enum logic [2:0] {
        WRITE_LOW = 3'd0,
        WRITE_HIGH = 3'd1,
        READ_REQUEST = 3'd2,
        READ_RESPONSE = 3'd3,
        PUBLISH_ROW = 3'd4,
        WAIT_BANK = 3'd5,
        ERROR = 3'd6
    } row_state_t;

endpackage : display_row_reader_pkg

module display_row_reader #(
    parameter int NX = 64,
    parameter int NY = 48,
    parameter int COL_WIDTH = (NX > 1) ? $clog2(NX) : 1,
    parameter int ROW_WIDTH = (NY > 1) ? $clog2(NY) : 1
) (display_row_reader_if.DUT reader_if);

    import display_row_reader_pkg::*;

    row_state_t state;

    logic [63:0] save_read_data;
    logic [31:0] save_framebuffer_base;
    logic saved_bank;
    logic [COL_WIDTH-1:0] fill_column;
    logic [ROW_WIDTH-1:0] fill_row;

    initial begin
        if (NX < 2 || (NX % 2) != 0)
            $fatal(1, "NX must be positive and even; got %0d", NX);

        if (NY < 1)
            $fatal(1, "NY must be positive; got %0d", NY);

        if (COL_WIDTH < ((NX > 1) ? $clog2(NX) : 1))
            $fatal(1, "COL_WIDTH is too small for NX=%0d", NX);

        if (ROW_WIDTH < ((NY > 1) ? $clog2(NY) : 1))
            $fatal(1, "ROW_WIDTH is too small for NY=%0d", NY);

        if (64'(NX) * 64'(NY) * 64'd4 > 64'h0800_0000)
            $fatal(1, "Framebuffer size exceeds 128 MiB");
    end

    assign reader_if.error = reader_if.reset_n && (state == ERROR);

    assign reader_if.req_valid = reader_if.reset_n && (state == READ_REQUEST);
    assign reader_if.rsp_ready = reader_if.reset_n && (state == READ_RESPONSE);

    // Convert the saved framebuffer byte address to an eight-byte word address.
    assign reader_if.req_word_addr = (save_framebuffer_base >> 3) + int'(fill_row) * (NX / 2) + (int'(fill_column) >> 1);

    // No writes to DDR
    assign reader_if.req_write = 1'b0;
    assign reader_if.req_wdata = '0;
    assign reader_if.req_wstrb = '0;

    assign reader_if.write_enable = reader_if.reset_n && ((state == WRITE_HIGH) || (state == WRITE_LOW));
    assign reader_if.write_bank = saved_bank;
    assign reader_if.write_column = (state == WRITE_HIGH) ? fill_column + 1'b1 : fill_column;

    assign reader_if.write_data = (state == WRITE_HIGH) ? save_read_data[63:32] : save_read_data[31:0];

    assign reader_if.free_ready = reader_if.reset_n && reader_if.init_calib_complete && (state == WAIT_BANK);

    assign reader_if.row_valid = reader_if.reset_n && (state == PUBLISH_ROW);
    assign reader_if.row_bank = saved_bank;
    assign reader_if.row_number = fill_row;

    always_ff @(posedge reader_if.ui_clk) begin
        if(!reader_if.reset_n) begin
            state <= WAIT_BANK;
            fill_column <= '0;
            fill_row <= '0;
            saved_bank <= 1'b0;
            save_read_data <= '0;
            save_framebuffer_base <= '0;
        end
        else begin
            case(state)
                READ_REQUEST: begin
                    if (reader_if.req_valid && reader_if.req_ready)
                        state <= READ_RESPONSE;
                end

                READ_RESPONSE: begin
                    if (reader_if.rsp_valid && reader_if.rsp_ready) begin
                        save_read_data <= reader_if.rsp_rdata;
                        state <= reader_if.rsp_error ? ERROR : WRITE_LOW;
                    end
                end

                WRITE_LOW: begin
                    state <= WRITE_HIGH;
                end

                WRITE_HIGH: begin
                    if (int'(fill_column) + 2 >= NX) begin
                        state <= PUBLISH_ROW;
                    end
                    else begin
                        fill_column <= fill_column + 2;
                        state <= READ_REQUEST;
                    end
                end

                PUBLISH_ROW: begin
                    if (reader_if.row_valid && reader_if.row_ready) begin
                        if (fill_row == NY - 1)
                            fill_row <= '0;
                        else
                            fill_row <= fill_row + 1'b1;

                        state <= WAIT_BANK;
                    end
                end

                WAIT_BANK: begin
                    if (reader_if.free_valid && reader_if.free_ready) begin
                        saved_bank  <= reader_if.free_bank;
                        fill_column <= '0;

                        if (fill_row == 0)
                            save_framebuffer_base <= reader_if.framebuffer_base;

                        state <= READ_REQUEST;
                    end
                end

                ERROR: begin end
                default: begin end
            endcase
        end
    end

endmodule : display_row_reader