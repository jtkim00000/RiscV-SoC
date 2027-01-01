module ddr3_clock_domain #(
    parameter int unsigned ADDR_WIDTH = 4
) (ddr3_clock_domain_if.DUT ddr3cd_if);

    localparam int unsigned REQ_WIDTH = 97;
    localparam int unsigned RSP_WIDTH = 65;
    // Either reset flushes BOTH queues. Release reset synchronously in each
    // domain. Reset the connected memory-access FSM and DDR request adapter
    // on the same event, so an old external response cannot enter a new epoch.
    // Outstanding requests/responses are discarded, not replayed.
    logic bridge_reset_n;
    (* ASYNC_REG = "TRUE" *) logic [1:0] cpu_reset_pipe;
    logic cpu_fifo_reset_n;

    assign bridge_reset_n = ddr3cd_if.cpu_reset_n && ddr3cd_if.ui_reset_n;
    assign cpu_fifo_reset_n = cpu_reset_pipe[1];

    always_ff @(posedge ddr3cd_if.clk_100Mhz or negedge bridge_reset_n) begin
        if (!bridge_reset_n)
            cpu_reset_pipe <= '0;
        else
            cpu_reset_pipe <= {cpu_reset_pipe[0], 1'b1};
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

    async_fifo_if #(.DATA_WIDTH(REQ_WIDTH)) request_if
        (.write_clk(ddr3cd_if.clk_100Mhz), .read_clk(ddr3cd_if.ui_clk));
    async_fifo_if #(.DATA_WIDTH(RSP_WIDTH)) response_if
        (.write_clk(ddr3cd_if.ui_clk), .read_clk(ddr3cd_if.clk_100Mhz));
    async_fifo #(.DATA_WIDTH(REQ_WIDTH), .ADDR_WIDTH(ADDR_WIDTH)) request_fifo(request_if.DUT);
    async_fifo #(.DATA_WIDTH(RSP_WIDTH), .ADDR_WIDTH(ADDR_WIDTH)) response_fifo(response_if.DUT);

    // CPU-to-DDR request FIFO. Gate BOTH ends of each handshake during calibration.
    assign request_if.write_reset_n = ddr3cd_if.cpu_reset_n;
    assign request_if.read_reset_n = ddr3cd_if.ui_reset_n;
    assign request_if.write_valid = ddr3cd_if.cpu_req_valid && ddr3cd_if.cpu_init_calib_complete;
    assign request_if.write_data = {ddr3cd_if.cpu_req_write, ddr3cd_if.cpu_req_word_addr,
        ddr3cd_if.cpu_req_wdata, ddr3cd_if.cpu_req_wstrb};
    assign ddr3cd_if.cpu_req_ready = request_if.write_ready && ddr3cd_if.cpu_init_calib_complete;
    assign request_if.read_ready = ddr3cd_if.ddr_req_ready && ddr3cd_if.ddr_init_calib_complete;
    assign ddr3cd_if.ddr_req_valid = request_if.read_valid && ddr3cd_if.ddr_init_calib_complete;
    assign {ddr3cd_if.ddr_req_write, ddr3cd_if.ddr_req_word_addr,
        ddr3cd_if.ddr_req_wdata, ddr3cd_if.ddr_req_wstrb} =
        ddr3cd_if.ddr_req_valid ? request_if.read_data : '0;

    // DDR-to-CPU response FIFO.
    assign response_if.write_reset_n = ddr3cd_if.ui_reset_n;
    assign response_if.read_reset_n = ddr3cd_if.cpu_reset_n;
    assign response_if.write_valid = ddr3cd_if.ddr_rsp_valid;
    assign response_if.write_data = {ddr3cd_if.ddr_rsp_error, ddr3cd_if.ddr_rsp_rdata};
    assign ddr3cd_if.ddr_rsp_ready = response_if.write_ready;
    assign response_if.read_ready = ddr3cd_if.cpu_rsp_ready;
    assign ddr3cd_if.cpu_rsp_valid = response_if.read_valid;
    assign {ddr3cd_if.cpu_rsp_error, ddr3cd_if.cpu_rsp_rdata} = response_if.read_data;
endmodule : ddr3_clock_domain
