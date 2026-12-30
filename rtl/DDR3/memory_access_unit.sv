package memory_access_unit_pkg;

    typedef enum logic [2:0] {
        IDLE           = 3'd0,
        READ_REQUEST   = 3'd1,
        READ_RESPONSE  = 3'd2,
        WRITE_REQUEST  = 3'd3,
        WRITE_RESPONSE = 3'd4,
        COMPLETE       = 3'd5
    } mem_state_t;

endpackage : memory_access_unit_pkg


module memory_access_unit (memory_access_unit_if.DUT mau_if);

    import memory_access_unit_pkg::*;

    mem_state_t state;

    logic [31:0] save_addr;
    logic [31:0] save_write_data;
    logic [31:0] save_read_data;
    logic [1:0] save_num_bytes;
    logic save_sz;

    logic save_error;

    logic [5:0] bit_shift;
    logic [63:0] read_data_shifted;
    logic [31:0] read_data_extended;
    logic [63:0] write_data_shifted;
    logic [7:0] write_strobe;

    int unsigned byte_count;
    logic request_error;

    assign bit_shift = {save_addr[2:0], 3'b000};

    always_comb begin
        byte_count = 0;

        case (mau_if.num_bytes)
            2'b00: byte_count = 1;
            2'b01: byte_count = 2;
            2'b11: byte_count = 4;
            default: byte_count = 0;
        endcase

        // Cross-word accesses require a future two-transaction path.
        request_error = (byte_count == 0) ||
                        (int'(mau_if.addr[2:0]) + byte_count > 8) ||
                        (mau_if.addr[31:27] != 0) || (mau_if.load && mau_if.store);
    end

    always_comb begin
        read_data_shifted = mau_if.rsp_rdata >> bit_shift;
        read_data_extended = '0;

        case (save_num_bytes)
            2'b00: begin // Byte
                read_data_extended = save_sz
                    ? {{24{read_data_shifted[7]}}, read_data_shifted[7:0]}
                    : {24'd0, read_data_shifted[7:0]};
            end

            2'b01: begin // Halfword
                read_data_extended = save_sz
                    ? {{16{read_data_shifted[15]}}, read_data_shifted[15:0]}
                    : {16'd0, read_data_shifted[15:0]};
            end

            2'b11: begin // Word
                read_data_extended = read_data_shifted[31:0];
            end

            default: begin
                read_data_extended = '0;
            end
        endcase
    end

    always_comb begin
        write_data_shifted = {32'd0, save_write_data} << bit_shift;
        write_strobe = '0;

        case (save_num_bytes)
            2'b00: write_strobe = 8'h01 << save_addr[2:0];
            2'b01: write_strobe = 8'h03 << save_addr[2:0];
            2'b11: write_strobe = 8'h0F << save_addr[2:0];
            default: write_strobe = '0;
        endcase
    end

    // State outputs
    always_comb begin
        mau_if.req_valid = 1'b0;
        mau_if.req_write = 1'b0;
        mau_if.req_word_addr = '0;
        mau_if.req_wdata = '0;
        mau_if.req_wstrb = '0;
        mau_if.rsp_ready = 1'b0;

        mau_if.read_data = '0;
        mau_if.mem_stall = 1'b0;
        mau_if.error = 1'b0;

        if (mau_if.reset_n) begin
            case (state)
                IDLE: begin
                    mau_if.mem_stall = mau_if.load || mau_if.store;
                end

                READ_REQUEST: begin
                    mau_if.mem_stall = 1'b1;
                    mau_if.req_valid = mau_if.init_calib_complete;
                    mau_if.req_word_addr = save_addr[26:3];
                end

                READ_RESPONSE: begin
                    mau_if.mem_stall = 1'b1;
                    mau_if.rsp_ready = 1'b1;
                end

                WRITE_REQUEST: begin
                    mau_if.mem_stall = 1'b1;
                    mau_if.req_valid = mau_if.init_calib_complete;
                    mau_if.req_write = 1'b1;
                    mau_if.req_word_addr = save_addr[26:3];
                    mau_if.req_wdata = write_data_shifted;
                    mau_if.req_wstrb = write_strobe;
                end

                WRITE_RESPONSE: begin
                    mau_if.mem_stall = 1'b1;
                    mau_if.rsp_ready = 1'b1;
                end

                COMPLETE: begin
                    mau_if.read_data = save_read_data;
                    mau_if.error = save_error;
                end

                default: begin end
            endcase
        end
    end

    always_ff @(posedge mau_if.clk) begin
        if (!mau_if.reset_n) begin
            state <= IDLE;
            save_addr <= '0;
            save_write_data <= '0;
            save_read_data <= '0;
            save_num_bytes <= '0;
            save_sz <= 1'b0;
            save_error <= 1'b0;
        end
        else begin
            case (state)
                IDLE: begin
                    if (mau_if.load || mau_if.store) begin
                        save_addr <= mau_if.addr;
                        save_write_data <= mau_if.write_data;
                        save_num_bytes <= mau_if.num_bytes;
                        save_sz <= mau_if.sz;
                        save_read_data <= '0;
                        save_error <= request_error;

                        if (request_error)
                            state <= COMPLETE;
                        else if (mau_if.load)
                            state <= READ_REQUEST;
                        else
                            state <= WRITE_REQUEST;
                    end
                end

                READ_REQUEST: begin
                    if (mau_if.req_valid && mau_if.req_ready)
                        state <= READ_RESPONSE;
                end

                READ_RESPONSE: begin
                    if (mau_if.rsp_valid && mau_if.rsp_ready) begin
                        save_read_data <= mau_if.rsp_error ? 32'd0 : read_data_extended;
                        save_error <= mau_if.rsp_error;
                        state <= COMPLETE;
                    end
                end

                WRITE_REQUEST: begin
                    if (mau_if.req_valid && mau_if.req_ready)
                        state <= WRITE_RESPONSE;
                end

                WRITE_RESPONSE: begin
                    if (mau_if.rsp_valid && mau_if.rsp_ready) begin
                        save_error <= mau_if.rsp_error;
                        state <= COMPLETE;
                    end
                end

                COMPLETE: begin
                    state <= IDLE;
                end

                default: begin
                    state <= IDLE;
                end
            endcase
        end
    end

endmodule : memory_access_unit
