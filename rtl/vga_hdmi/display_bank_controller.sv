package display_bank_controller_pkg;

    typedef enum logic [2:0] {
        INIT_BANK_0,
        INIT_BANK_1,
        WAIT_ROW,
        ARMED_ROW,
        DISPLAY_ROW,
        RETURN_BANK,
        ERROR
    } bank_state_t;

endpackage : display_bank_controller_pkg

module display_bank_controller #(
    parameter int NX=64,
    parameter int NY=48,
    parameter int COL_WIDTH=(NX>1)?$clog2(NX):1,
    parameter int ROW_WIDTH=(NY>1)?$clog2(NY):1
) (display_bank_controller_if.DUT bank_if);

    import display_bank_controller_pkg::*;
    bank_state_t state;
    logic saved_bank,started,fault_pending;
    logic [ROW_WIDTH-1:0] expected_row;

    initial begin
        if(NX<1 || NY<1 || COL_WIDTH<((NX>1)?$clog2(NX):1) || ROW_WIDTH<((NY>1)?$clog2(NY):1))
            $fatal(1,"Invalid display bank controller dimensions");
        if(bank_if.NX!=NX || bank_if.NY!=NY || bank_if.COL_WIDTH!=COL_WIDTH || bank_if.ROW_WIDTH!=ROW_WIDTH)
            $fatal(1,"Bank controller and interface dimensions must match");
    end

    assign bank_if.row_ready=bank_if.reset_n && !fault_pending && (state==WAIT_ROW);
    assign bank_if.free_valid=bank_if.reset_n && ((state==INIT_BANK_0) || (state==INIT_BANK_1) || (state==RETURN_BANK));
    assign bank_if.free_bank=(state==INIT_BANK_0)?1'b0:(state==INIT_BANK_1)?1'b1:saved_bank;
    assign bank_if.read_enable=bank_if.reset_n && !fault_pending && (state==DISPLAY_ROW) && bank_if.cell_read_enable;
    assign bank_if.read_bank=saved_bank;
    assign bank_if.read_column=bank_if.cell_column;
    assign bank_if.underflow=bank_if.reset_n && ((state==ERROR) || fault_pending);

    always_ff @(posedge bank_if.pixel_clk) begin
        if(!bank_if.reset_n) begin
            state<=INIT_BANK_0;
            saved_bank<=0;
            expected_row<='0;
            started<=0;
            fault_pending<=0;
            bank_if.pixel_data_valid<=0;
        end else begin
            bank_if.pixel_data_valid<=bank_if.read_enable;
            case(state)
                INIT_BANK_0: begin
                    if(bank_if.free_valid && bank_if.free_ready) state<=INIT_BANK_1;
                end
                INIT_BANK_1: begin
                    if(bank_if.free_valid && bank_if.free_ready) state<=WAIT_ROW;
                end
                WAIT_ROW: begin
                    // A row accepted on its preparation edge meets the deadline.
                    if(bank_if.row_valid && bank_if.row_ready) begin
                        if(bank_if.row_number!=expected_row) state<=ERROR;
                        else begin
                            saved_bank<=bank_if.row_bank;
                            if(bank_if.row_prepare && bank_if.prepare_row==expected_row) begin
                                started<=1;
                                state<=DISPLAY_ROW;
                            end else if(bank_if.row_prepare && started) state<=ERROR;
                            else state<=ARMED_ROW;
                        end
                    end else if(started && bank_if.row_prepare) state<=ERROR;
                end
                ARMED_ROW: begin
                    if(bank_if.row_prepare) begin
                        if(bank_if.prepare_row==expected_row) begin
                            started<=1;
                            state<=DISPLAY_ROW;
                        end else if(started) state<=ERROR;
                    end
                end
                DISPLAY_ROW: begin
                    if(bank_if.row_prepare) state<=ERROR;
                    else if(bank_if.row_done) state<=RETURN_BANK;
                end
                RETURN_BANK: begin
                    // Finish this valid/ready transfer even if a deadline is missed.
                    if(bank_if.row_prepare) fault_pending<=1;
                    if(bank_if.free_valid && bank_if.free_ready) begin
                        if(fault_pending || bank_if.row_prepare) state<=ERROR;
                        else begin
                            expected_row<=(expected_row==NY-1)?'0:expected_row+1'b1;
                            state<=WAIT_ROW;
                        end
                    end
                end
                ERROR: begin end
                default: state<=ERROR;
            endcase
        end
    end
endmodule : display_bank_controller
