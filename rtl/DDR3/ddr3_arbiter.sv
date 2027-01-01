package ddr3_arbiter_pkg;
    typedef enum logic [1:0] {
        IDLE,
        SEND_REQUEST,
        WAIT_RESPONSE
    } arbiter_state_t;
endpackage : ddr3_arbiter_pkg

module ddr3_arbiter (ddr3_arbiter_if.DUT arbiter_if);
    import ddr3_arbiter_pkg::*;

    arbiter_state_t state;
    logic owner, last_owner, selected_owner;
    logic save_req_write;
    logic [23:0] save_req_word_addr;
    logic [63:0] save_req_wdata;
    logic [7:0] save_req_wstrb;

    // Owner 0 = CPU, owner 1 = display. Ties go to the previous loser's side.
    always_comb begin
        if (arbiter_if.cpu_req_valid && arbiter_if.display_req_valid)
            selected_owner = !last_owner;
        else
            selected_owner = arbiter_if.display_req_valid;
    end

    // State outputs. Unselected response outputs and inactive requests are zero.
    always_comb begin
        arbiter_if.cpu_req_ready = 1'b0;
        arbiter_if.display_req_ready = 1'b0;
        arbiter_if.cpu_rsp_valid = 1'b0;
        arbiter_if.cpu_rsp_rdata = '0;
        arbiter_if.cpu_rsp_error = 1'b0;
        arbiter_if.display_rsp_valid = 1'b0;
        arbiter_if.display_rsp_rdata = '0;
        arbiter_if.display_rsp_error = 1'b0;
        arbiter_if.req_valid = 1'b0;
        arbiter_if.req_write = 1'b0;
        arbiter_if.req_word_addr = '0;
        arbiter_if.req_wdata = '0;
        arbiter_if.req_wstrb = '0;
        arbiter_if.rsp_ready = 1'b0;

        if (arbiter_if.reset_n) begin
            case (state)
                IDLE: begin
                    if (arbiter_if.cpu_req_valid || arbiter_if.display_req_valid) begin
                        arbiter_if.cpu_req_ready = !selected_owner;
                        arbiter_if.display_req_ready = selected_owner;
                    end
                end
                SEND_REQUEST: begin
                    arbiter_if.req_valid = 1'b1;
                    arbiter_if.req_write = save_req_write;
                    arbiter_if.req_word_addr = save_req_word_addr;
                    arbiter_if.req_wdata = save_req_wdata;
                    arbiter_if.req_wstrb = save_req_wstrb;
                end
                WAIT_RESPONSE: begin
                    if (owner) begin
                        arbiter_if.display_rsp_valid = arbiter_if.rsp_valid;
                        arbiter_if.display_rsp_rdata = arbiter_if.rsp_valid ? arbiter_if.rsp_rdata : '0;
                        arbiter_if.display_rsp_error = arbiter_if.rsp_valid && arbiter_if.rsp_error;
                        arbiter_if.rsp_ready = arbiter_if.display_rsp_ready;
                    end
                    else begin
                        arbiter_if.cpu_rsp_valid = arbiter_if.rsp_valid;
                        arbiter_if.cpu_rsp_rdata = arbiter_if.rsp_valid ? arbiter_if.rsp_rdata : '0;
                        arbiter_if.cpu_rsp_error = arbiter_if.rsp_valid && arbiter_if.rsp_error;
                        arbiter_if.rsp_ready = arbiter_if.cpu_rsp_ready;
                    end
                end
                default: begin end
            endcase
        end
    end

    always_ff @(posedge arbiter_if.ui_clk) begin
        if (!arbiter_if.reset_n) begin
            state <= IDLE;
            owner <= 1'b0;
            last_owner <= 1'b1; // Deterministic first tie: CPU.
            save_req_write <= 1'b0;
            save_req_word_addr <= '0;
            save_req_wdata <= '0;
            save_req_wstrb <= '0;
        end
        else begin
            case (state)
                IDLE: begin
                    if ((arbiter_if.cpu_req_valid && arbiter_if.cpu_req_ready) ||
                        (arbiter_if.display_req_valid && arbiter_if.display_req_ready)) begin
                        owner <= selected_owner;
                        last_owner <= selected_owner;
                        if (selected_owner) begin
                            save_req_write <= arbiter_if.display_req_write;
                            save_req_word_addr <= arbiter_if.display_req_word_addr;
                            save_req_wdata <= arbiter_if.display_req_wdata;
                            save_req_wstrb <= arbiter_if.display_req_wstrb;
                        end
                        else begin
                            save_req_write <= arbiter_if.cpu_req_write;
                            save_req_word_addr <= arbiter_if.cpu_req_word_addr;
                            save_req_wdata <= arbiter_if.cpu_req_wdata;
                            save_req_wstrb <= arbiter_if.cpu_req_wstrb;
                        end
                        state <= SEND_REQUEST;
                    end
                end
                SEND_REQUEST: begin
                    if (arbiter_if.req_valid && arbiter_if.req_ready)
                        state <= WAIT_RESPONSE;
                end
                WAIT_RESPONSE: begin
                    if (arbiter_if.rsp_valid && arbiter_if.rsp_ready)
                        state <= IDLE;
                end
                default: state <= IDLE;
            endcase
        end
    end
endmodule : ddr3_arbiter
