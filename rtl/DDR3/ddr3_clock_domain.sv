module ddr3_clock_domain #(
    parameter int unsigned ADDR_WIDTH = 4
) (ddr3_clock_domain_if.DUT ddr3cd_if);

    localparam int unsigned DEPTH = 1 << ADDR_WIDTH;
    localparam int unsigned REQ_WIDTH = 97;
    localparam int unsigned RSP_WIDTH = 65;
    // In Gray code, a full-buffer separation inverts the upper TWO bits.
    // This mask also supports ADDR_WIDTH=1 (a two-entry FIFO).
    localparam logic [ADDR_WIDTH:0] FULL_MASK = {2'b11, {(ADDR_WIDTH-1){1'b0}}};

    initial begin
        if (ADDR_WIDTH < 1)
            $fatal(1, "ADDR_WIDTH must be at least 1");
    end

    (* ram_style = "distributed" *) logic [REQ_WIDTH-1:0] req_fifo [0:DEPTH-1];
    (* ram_style = "distributed" *) logic [RSP_WIDTH-1:0] rsp_fifo [0:DEPTH-1];

    // Either reset flushes BOTH queues. Release reset synchronously in each
    // domain. Reset the connected memory-access FSM and DDR request adapter
    // on the same event, so an old external response cannot enter a new epoch.
    // Outstanding requests/responses are discarded, not replayed.
    logic bridge_reset_n;
    (* ASYNC_REG = "TRUE" *) logic [1:0] cpu_reset_pipe;
    (* ASYNC_REG = "TRUE" *) logic [1:0] ui_reset_pipe;
    logic cpu_fifo_reset_n, ui_fifo_reset_n;

    assign bridge_reset_n = ddr3cd_if.cpu_reset_n && ddr3cd_if.ui_reset_n;
    assign cpu_fifo_reset_n = cpu_reset_pipe[1];
    assign ui_fifo_reset_n = ui_reset_pipe[1];

    always_ff @(posedge ddr3cd_if.clk_100Mhz or negedge bridge_reset_n) begin
        if (!bridge_reset_n)
            cpu_reset_pipe <= '0;
        else
            cpu_reset_pipe <= {cpu_reset_pipe[0], 1'b1};
    end

    always_ff @(posedge ddr3cd_if.ui_clk or negedge bridge_reset_n) begin
        if (!bridge_reset_n)
            ui_reset_pipe <= '0;
        else
            ui_reset_pipe <= {ui_reset_pipe[0], 1'b1};
    end

    // Calibration is a single-bit level, synchronized into the CPU domain.
    (* ASYNC_REG = "TRUE" *) logic calib_meta, calib_sync;
    always_ff @(posedge ddr3cd_if.clk_100Mhz or negedge cpu_fifo_reset_n) begin
        if (!cpu_fifo_reset_n) begin
            calib_meta <= 1'b0;
            calib_sync <= 1'b0;
        end
        else begin
            calib_meta <= ddr3cd_if.ddr_init_calib_complete;
            calib_sync <= calib_meta;
        end
    end
    assign ddr3cd_if.cpu_init_calib_complete = cpu_fifo_reset_n && calib_sync;

    logic req_full, req_full_next, req_empty, req_empty_next;
    logic rsp_full, rsp_full_next, rsp_empty, rsp_empty_next;
    logic req_write_fire, req_read_fire, rsp_write_fire, rsp_read_fire;

    assign ddr3cd_if.cpu_req_ready = cpu_fifo_reset_n && ddr3cd_if.cpu_init_calib_complete && !req_full;
    assign ddr3cd_if.ddr_req_valid = ui_fifo_reset_n && ddr3cd_if.ddr_init_calib_complete && !req_empty;
    assign ddr3cd_if.ddr_rsp_ready = ui_fifo_reset_n && !rsp_full;
    assign ddr3cd_if.cpu_rsp_valid = cpu_fifo_reset_n && !rsp_empty;

    assign req_write_fire = ddr3cd_if.cpu_req_valid && ddr3cd_if.cpu_req_ready;
    assign req_read_fire = ddr3cd_if.ddr_req_valid && ddr3cd_if.ddr_req_ready;
    assign rsp_write_fire = ddr3cd_if.ddr_rsp_valid && ddr3cd_if.ddr_rsp_ready;
    assign rsp_read_fire = ddr3cd_if.cpu_rsp_valid && ddr3cd_if.cpu_rsp_ready;

    logic [ADDR_WIDTH:0] req_write_pointer, req_write_pointer_next;
    (* KEEP = "TRUE" *) logic [ADDR_WIDTH:0] req_write_gray;
    logic [ADDR_WIDTH:0] req_write_gray_next;
    (* ASYNC_REG = "TRUE" *) logic [ADDR_WIDTH:0] req_write_gray_meta;
    (* ASYNC_REG = "TRUE" *) logic [ADDR_WIDTH:0] req_write_gray_sync;

    assign req_write_pointer_next = req_write_pointer + req_write_fire;
    assign req_write_gray_next = req_write_pointer_next ^ (req_write_pointer_next >> 1);

    logic [ADDR_WIDTH:0] req_read_pointer, req_read_pointer_next;
    (* KEEP = "TRUE" *) logic [ADDR_WIDTH:0] req_read_gray;
    logic [ADDR_WIDTH:0] req_read_gray_next;
    (* ASYNC_REG = "TRUE" *) logic [ADDR_WIDTH:0] req_read_gray_meta;
    (* ASYNC_REG = "TRUE" *) logic [ADDR_WIDTH:0] req_read_gray_sync;

    assign req_read_pointer_next = req_read_pointer + req_read_fire;
    assign req_read_gray_next = req_read_pointer_next ^ (req_read_pointer_next >> 1);

    logic [ADDR_WIDTH:0] rsp_write_pointer, rsp_write_pointer_next;
    (* KEEP = "TRUE" *) logic [ADDR_WIDTH:0] rsp_write_gray;
    logic [ADDR_WIDTH:0] rsp_write_gray_next;
    (* ASYNC_REG = "TRUE" *) logic [ADDR_WIDTH:0] rsp_write_gray_meta;
    (* ASYNC_REG = "TRUE" *) logic [ADDR_WIDTH:0] rsp_write_gray_sync;

    assign rsp_write_pointer_next = rsp_write_pointer + rsp_write_fire;
    assign rsp_write_gray_next = rsp_write_pointer_next ^ (rsp_write_pointer_next >> 1);

    logic [ADDR_WIDTH:0] rsp_read_pointer, rsp_read_pointer_next;
    (* KEEP = "TRUE" *) logic [ADDR_WIDTH:0] rsp_read_gray;
    logic [ADDR_WIDTH:0] rsp_read_gray_next;
    (* ASYNC_REG = "TRUE" *) logic [ADDR_WIDTH:0] rsp_read_gray_meta;
    (* ASYNC_REG = "TRUE" *) logic [ADDR_WIDTH:0] rsp_read_gray_sync;

    assign rsp_read_pointer_next = rsp_read_pointer + rsp_read_fire;
    assign rsp_read_gray_next = rsp_read_pointer_next ^ (rsp_read_pointer_next >> 1);

    // First-word fall-through: consume the currently presented head entry
    // on valid && ready. Invalid outputs are masked; RAM is not reset.
    assign {ddr3cd_if.ddr_req_write, ddr3cd_if.ddr_req_word_addr, ddr3cd_if.ddr_req_wdata, ddr3cd_if.ddr_req_wstrb} =
        ddr3cd_if.ddr_req_valid ? req_fifo[req_read_pointer[ADDR_WIDTH-1:0]] : '0;
    assign {ddr3cd_if.cpu_rsp_error, ddr3cd_if.cpu_rsp_rdata} =
        ddr3cd_if.cpu_rsp_valid ? rsp_fifo[rsp_read_pointer[ADDR_WIDTH-1:0]] : '0;

    always_ff @(posedge ddr3cd_if.clk_100Mhz) begin
        if (req_write_fire)
            req_fifo[req_write_pointer[ADDR_WIDTH-1:0]] <=
                {ddr3cd_if.cpu_req_write, ddr3cd_if.cpu_req_word_addr, ddr3cd_if.cpu_req_wdata, ddr3cd_if.cpu_req_wstrb};
    end

    always_ff @(posedge ddr3cd_if.ui_clk) begin
        if (rsp_write_fire)
            rsp_fifo[rsp_write_pointer[ADDR_WIDTH-1:0]] <= {ddr3cd_if.ddr_rsp_error, ddr3cd_if.ddr_rsp_rdata};
    end

    assign req_full_next = (req_write_gray_next == (req_read_gray_sync ^ FULL_MASK));
    assign req_empty_next = (req_read_gray_next == req_write_gray_sync);
    assign rsp_full_next = (rsp_write_gray_next == (rsp_read_gray_sync ^ FULL_MASK));
    assign rsp_empty_next = (rsp_read_gray_next == rsp_write_gray_sync);

    // Req write pointer and its local status flag.
    always_ff @(posedge ddr3cd_if.clk_100Mhz or negedge cpu_fifo_reset_n) begin
        if (!cpu_fifo_reset_n) begin
            req_write_pointer <= '0;
            req_write_gray <= '0;
            req_full <= 1'b0;
        end
        else begin
            req_write_pointer <= req_write_pointer_next;
            req_write_gray <= req_write_gray_next;
            req_full <= req_full_next;
        end
    end

    // Req read pointer and its local status flag.
    always_ff @(posedge ddr3cd_if.ui_clk or negedge ui_fifo_reset_n) begin
        if (!ui_fifo_reset_n) begin
            req_read_pointer <= '0;
            req_read_gray <= '0;
            req_empty <= 1'b1;
        end
        else begin
            req_read_pointer <= req_read_pointer_next;
            req_read_gray <= req_read_gray_next;
            req_empty <= req_empty_next;
        end
    end

    // Rsp write pointer and its local status flag.
    always_ff @(posedge ddr3cd_if.ui_clk or negedge ui_fifo_reset_n) begin
        if (!ui_fifo_reset_n) begin
            rsp_write_pointer <= '0;
            rsp_write_gray <= '0;
            rsp_full <= 1'b0;
        end
        else begin
            rsp_write_pointer <= rsp_write_pointer_next;
            rsp_write_gray <= rsp_write_gray_next;
            rsp_full <= rsp_full_next;
        end
    end

    // Rsp read pointer and its local status flag.
    always_ff @(posedge ddr3cd_if.clk_100Mhz or negedge cpu_fifo_reset_n) begin
        if (!cpu_fifo_reset_n) begin
            rsp_read_pointer <= '0;
            rsp_read_gray <= '0;
            rsp_empty <= 1'b1;
        end
        else begin
            rsp_read_pointer <= rsp_read_pointer_next;
            rsp_read_gray <= rsp_read_gray_next;
            rsp_empty <= rsp_empty_next;
        end
    end

    // Cross the registered Gray pointer into the opposite domain.
    always_ff @(posedge ddr3cd_if.ui_clk or negedge ui_fifo_reset_n) begin
        if (!ui_fifo_reset_n) begin
            req_write_gray_meta <= '0;
            req_write_gray_sync <= '0;
        end
        else begin
            req_write_gray_meta <= req_write_gray;
            req_write_gray_sync <= req_write_gray_meta;
        end
    end

    // Cross the registered Gray pointer into the opposite domain.
    always_ff @(posedge ddr3cd_if.clk_100Mhz or negedge cpu_fifo_reset_n) begin
        if (!cpu_fifo_reset_n) begin
            req_read_gray_meta <= '0;
            req_read_gray_sync <= '0;
        end
        else begin
            req_read_gray_meta <= req_read_gray;
            req_read_gray_sync <= req_read_gray_meta;
        end
    end

    // Cross the registered Gray pointer into the opposite domain.
    always_ff @(posedge ddr3cd_if.clk_100Mhz or negedge cpu_fifo_reset_n) begin
        if (!cpu_fifo_reset_n) begin
            rsp_write_gray_meta <= '0;
            rsp_write_gray_sync <= '0;
        end
        else begin
            rsp_write_gray_meta <= rsp_write_gray;
            rsp_write_gray_sync <= rsp_write_gray_meta;
        end
    end

    // Cross the registered Gray pointer into the opposite domain.
    always_ff @(posedge ddr3cd_if.ui_clk or negedge ui_fifo_reset_n) begin
        if (!ui_fifo_reset_n) begin
            rsp_read_gray_meta <= '0;
            rsp_read_gray_sync <= '0;
        end
        else begin
            rsp_read_gray_meta <= rsp_read_gray;
            rsp_read_gray_sync <= rsp_read_gray_meta;
        end
    end

endmodule : ddr3_clock_domain
