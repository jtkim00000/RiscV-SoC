module top #(
    parameter int VIDEO_NX = 64,
    parameter int VIDEO_NY = 48,
    parameter logic [31:0] FRAMEBUFFER_BASE = 32'h0000_4000,
    parameter string PROGRAM_INIT_FILE0 = "",
    parameter string PROGRAM_INIT_FILE1 = "",
    parameter string PROGRAM_INIT_FILE2 = "",
    parameter string PROGRAM_INIT_FILE3 = "",
    parameter bit REQUIRE_PROGRAM_INIT = 1'b1,
    parameter bit ENABLE_DDR_CALIBRATION_ILA = 1'b1
) (
    input clk,
    input reset_btn,
    // Dedicated external 100 MHz differential DDR oscillator (C1/B1).
    input sys_clk_p,
    input sys_clk_n,
    // Seven Segment Display Clock Counter
    output [7:0] cathode0,
    output [7:0] cathode1,
    output [3:0] anode0,
    output [3:0] anode1,
    // HDMI/VGA Output Display
    output hdmi_clk_n,
	output hdmi_clk_p,
	output [2:0] hdmi_tx_n,
    output [2:0] hdmi_tx_p,
    // External DDR3 memory
    output [12:0] ddr3_addr,
    output [2:0] ddr3_ba,
    output ddr3_cas_n,
    output [0:0] ddr3_ck_n,
    output [0:0] ddr3_ck_p,
    output [0:0] ddr3_cke,
    output [1:0] ddr3_dm,
    inout [15:0] ddr3_dq,
    inout [1:0] ddr3_dqs_n,
    inout [1:0] ddr3_dqs_p,
    output [0:0] ddr3_odt,
    output ddr3_ras_n,
    output ddr3_reset_n,
    output ddr3_we_n
);


    localparam int VIDEO_COL_WIDTH = (VIDEO_NX > 1) ? $clog2(VIDEO_NX) : 1;
    localparam int VIDEO_ROW_WIDTH = (VIDEO_NY > 1) ? $clog2(VIDEO_NY) : 1;
    localparam int ROW_TOKEN_WIDTH = VIDEO_ROW_WIDTH + 1;

    initial begin
        // The board build must not silently synthesize an empty instruction ROM.
        // A simulation that injects instructions hierarchically can opt out.
        if (REQUIRE_PROGRAM_INIT &&
            (PROGRAM_INIT_FILE0 == "" || PROGRAM_INIT_FILE1 == "" ||
             PROGRAM_INIT_FILE2 == "" || PROGRAM_INIT_FILE3 == ""))
            $fatal(1, "No instruction image selected. Use ip/programs/program_memory.tcl to select a hex image from showcase_programs before synthesis.");
        if (FRAMEBUFFER_BASE[2:0] != 0 ||
            64'(FRAMEBUFFER_BASE) + 64'(VIDEO_NX) * 64'(VIDEO_NY) * 64'd4 > 64'h0800_0000)
            $fatal(1, "Framebuffer must be eight-byte aligned and fit in DDR3");
    end

    // ========================================
    //  CLOCKS & RESET
    // ========================================

    logic clk_input, clk_100mhz;
    logic cpu_clk, clk_25MHz, clk_125MHz, clock_locked;
    logic ui_clk, ddr_reset_n, init_calib_complete;
    logic reset_request, display_reset_request;
    logic display_ui_reset_n, display_pixel_reset_n;

    (* ASYNC_REG = "TRUE" *) logic [1:0] reset_pipe = 2'b11;
    (* ASYNC_REG = "TRUE" *) logic [1:0] display_ui_reset_pipe = 2'b11;
    (* ASYNC_REG = "TRUE" *) logic [1:0] video_reset_pipe = 2'b11;

    IBUF system_clock_input (.I(clk), .O(clk_input));
    BUFG system_clock_buffer (.I(clk_input), .O(clk_100mhz));

    clk_wiz_0 clk_wiz (
        .clk_out1(clk_25MHz),
        .clk_out2(clk_125MHz),
        .cpu_clk(cpu_clk),
        .reset(1'b0),
        .locked(clock_locked),
        .clk_in1(clk_100mhz)
    );

    assign reset_request = reset_btn || !clock_locked;
    // A DDR reset restarts every display owner/token participant as one epoch.
    assign display_reset_request = reset_request || !ddr_reset_n;
    assign display_ui_reset_n = !display_ui_reset_pipe[1];
    assign display_pixel_reset_n = !video_reset_pipe[1];

    always_ff @(posedge cpu_clk or posedge reset_request) begin
        if (reset_request)
            reset_pipe <= 2'b11;
        else
            reset_pipe <= {reset_pipe[0], 1'b0};
    end

    always_ff @(posedge ui_clk or posedge display_reset_request) begin
        if (display_reset_request)
            display_ui_reset_pipe <= 2'b11;
        else
            display_ui_reset_pipe <= {display_ui_reset_pipe[0], 1'b0};
    end

    always_ff @(posedge clk_25MHz or posedge display_reset_request) begin
        if (display_reset_request)
            video_reset_pipe <= 2'b11;
        else
            video_reset_pipe <= {video_reset_pipe[0], 1'b0};
    end

    // ========================================
    //  INSTANTIATING INTERFACES
    // ========================================

    ddr3_arbiter_if arbiter_if (.ui_clk(ui_clk));

    display_row_reader_if #(
        .NX(VIDEO_NX),
        .NY(VIDEO_NY)
    ) reader_if (.ui_clk(ui_clk));

    async_fifo_if #(
        .DATA_WIDTH(ROW_TOKEN_WIDTH)
    ) ready_row_if (.write_clk(ui_clk), .read_clk(clk_25MHz));

    async_fifo_if #(
        .DATA_WIDTH(1)
    ) free_bank_if (.write_clk(clk_25MHz), .read_clk(ui_clk));

    display_buffer_if #(
        .NX(VIDEO_NX)
    ) buffer_if (.ui_clk(ui_clk), .pixel_clk(clk_25MHz));

    display_bank_controller_if #(
        .NX(VIDEO_NX),
        .NY(VIDEO_NY)
    ) bank_if (.pixel_clk(clk_25MHz));

    vga_wrapper_if #(
        .NX(VIDEO_NX),
        .NY(VIDEO_NY)
    ) vga_if (.clk(clk_25MHz));

    // ========================================
    //  INSTANTIATING MODULES
    // ========================================

    logic memory_error, display_error, display_underflow;

    // CPU DDR ports are already in ui_clk after the bridge inside cpu.sv.
    cpu #(
        .INIT_FILE0(PROGRAM_INIT_FILE0),
        .INIT_FILE1(PROGRAM_INIT_FILE1),
        .INIT_FILE2(PROGRAM_INIT_FILE2),
        .INIT_FILE3(PROGRAM_INIT_FILE3)
    ) cpu (
        .clk(cpu_clk),
        .reset(reset_pipe[1]),
        .ui_clk(ui_clk),
        .ddr_reset_n(ddr_reset_n),
        .init_calib_complete(init_calib_complete),
        .req_valid(arbiter_if.cpu_req_valid),
        .req_ready(arbiter_if.cpu_req_ready),
        .req_write(arbiter_if.cpu_req_write),
        .req_word_addr(arbiter_if.cpu_req_word_addr),
        .req_wdata(arbiter_if.cpu_req_wdata),
        .req_wstrb(arbiter_if.cpu_req_wstrb),
        .rsp_valid(arbiter_if.cpu_rsp_valid),
        .rsp_ready(arbiter_if.cpu_rsp_ready),
        .rsp_rdata(arbiter_if.cpu_rsp_rdata),
        .rsp_error(arbiter_if.cpu_rsp_error),
        .memory_error(memory_error)
    );

    ddr3_arbiter arbiter (arbiter_if.DUT);

    ddr3_subsystem_wrapper ddr3_subsystem (
        .clk_100mhz(clk_100mhz),
        .ddr_sys_clk_p(sys_clk_p),
        .ddr_sys_clk_n(sys_clk_n),
        .sys_rst(reset_request),
        .ui_clk(ui_clk),
        .axi_aresetn(ddr_reset_n),
        .init_calib_complete(init_calib_complete),
        .req_valid(arbiter_if.req_valid),
        .req_ready(arbiter_if.req_ready),
        .req_write(arbiter_if.req_write),
        .req_word_addr(arbiter_if.req_word_addr),
        .req_wdata(arbiter_if.req_wdata),
        .req_wstrb(arbiter_if.req_wstrb),
        .rsp_valid(arbiter_if.rsp_valid),
        .rsp_ready(arbiter_if.rsp_ready),
        .rsp_rdata(arbiter_if.rsp_rdata),
        .rsp_error(arbiter_if.rsp_error),
        .ddr3_addr(ddr3_addr),
        .ddr3_ba(ddr3_ba),
        .ddr3_cas_n(ddr3_cas_n),
        .ddr3_ck_n(ddr3_ck_n),
        .ddr3_ck_p(ddr3_ck_p),
        .ddr3_cke(ddr3_cke),
        .ddr3_dm(ddr3_dm),
        .ddr3_dq(ddr3_dq),
        .ddr3_dqs_n(ddr3_dqs_n),
        .ddr3_dqs_p(ddr3_dqs_p),
        .ddr3_odt(ddr3_odt),
        .ddr3_ras_n(ddr3_ras_n),
        .ddr3_reset_n(ddr3_reset_n),
        .ddr3_we_n(ddr3_we_n)
    );

    display_row_reader #(
        .NX(VIDEO_NX),
        .NY(VIDEO_NY)
    ) row_reader (reader_if.DUT);

    async_fifo #(
        .DATA_WIDTH(ROW_TOKEN_WIDTH),
        .ADDR_WIDTH(1)
    ) ready_rows (ready_row_if.DUT);

    async_fifo #(
        .DATA_WIDTH(1),
        .ADDR_WIDTH(1)
    ) free_banks (free_bank_if.DUT);

    display_buffer #(
        .NX(VIDEO_NX)
    ) display_buffer (buffer_if.DUT);

    display_bank_controller #(
        .NX(VIDEO_NX),
        .NY(VIDEO_NY)
    ) bank_controller (bank_if.DUT);

    vga_wrapper vga (vga_if.DUT);

    // ========================================
    //  WIRING CONNECTIONS
    // ========================================

    // DDR3 Arbiter: CPU and wrapper ports are grouped in their instances above.
    assign arbiter_if.reset_n = display_ui_reset_n;
    assign arbiter_if.display_req_valid = reader_if.req_valid;
    assign arbiter_if.display_req_write = reader_if.req_write;
    assign arbiter_if.display_req_word_addr = reader_if.req_word_addr;
    assign arbiter_if.display_req_wdata = reader_if.req_wdata;
    assign arbiter_if.display_req_wstrb = reader_if.req_wstrb;
    assign arbiter_if.display_rsp_ready = reader_if.rsp_ready;

    // DDR Row Reader
    assign reader_if.reset_n = display_ui_reset_n;
    assign reader_if.init_calib_complete = init_calib_complete;
    assign reader_if.framebuffer_base = FRAMEBUFFER_BASE;
    assign reader_if.req_ready = arbiter_if.display_req_ready;
    assign reader_if.rsp_valid = arbiter_if.display_rsp_valid;
    assign reader_if.rsp_rdata = arbiter_if.display_rsp_rdata;
    assign reader_if.rsp_error = arbiter_if.display_rsp_error;
    assign reader_if.free_valid = free_bank_if.read_valid;
    assign reader_if.free_bank = free_bank_if.read_data[0];
    assign reader_if.row_ready = ready_row_if.write_ready;

    // Completed Rows: ui_clk -> pixel clock; payload is {bank, row number}.
    assign ready_row_if.write_reset_n = display_ui_reset_n;
    assign ready_row_if.read_reset_n = display_pixel_reset_n;
    assign ready_row_if.write_valid = reader_if.row_valid;
    assign ready_row_if.write_data = {reader_if.row_bank, reader_if.row_number};
    assign ready_row_if.read_ready = bank_if.row_ready;

    // Free Banks: pixel clock -> ui_clk; the controller seeds banks 0 and 1.
    assign free_bank_if.write_reset_n = display_pixel_reset_n;
    assign free_bank_if.read_reset_n = display_ui_reset_n;
    assign free_bank_if.write_valid = bank_if.free_valid;
    assign free_bank_if.write_data = bank_if.free_bank;
    assign free_bank_if.read_ready = reader_if.free_ready;

    // Dual-Clock Display Buffer
    assign buffer_if.write_enable = reader_if.write_enable;
    assign buffer_if.write_bank = reader_if.write_bank;
    assign buffer_if.write_column = reader_if.write_column;
    assign buffer_if.write_data = reader_if.write_data;
    assign buffer_if.read_enable = bank_if.read_enable;
    assign buffer_if.read_bank = bank_if.read_bank;
    assign buffer_if.read_column = bank_if.read_column;

    // Pixel-Side Bank Ownership
    assign bank_if.reset_n = display_pixel_reset_n;
    assign bank_if.row_valid = ready_row_if.read_valid;
    assign bank_if.row_bank = ready_row_if.read_data[VIDEO_ROW_WIDTH];
    assign bank_if.row_number = ready_row_if.read_data[VIDEO_ROW_WIDTH-1:0];
    assign bank_if.free_ready = free_bank_if.write_ready;
    assign bank_if.cell_read_enable = vga_if.read_enable;
    assign bank_if.cell_column = vga_if.cell_column;
    assign bank_if.row_prepare = vga_if.row_prepare;
    assign bank_if.prepare_row = vga_if.prepare_row;
    assign bank_if.row_done = vga_if.row_done;

    // Video Wrapper: BRAM RGB and validity both return one pixel clock later.
    assign vga_if.clk_25MHz = clk_25MHz;
    assign vga_if.clk_125MHz = clk_125MHz;
    assign vga_if.clock_locked = clock_locked;
    assign vga_if.reset = video_reset_pipe[1];
    assign vga_if.rgb = buffer_if.read_data[23:0];
    assign vga_if.rgb_valid = display_pixel_reset_n && bank_if.pixel_data_valid;
    assign hdmi_clk_n = vga_if.hdmi_clk_n;
    assign hdmi_clk_p = vga_if.hdmi_clk_p;
    assign hdmi_tx_n = vga_if.hdmi_tx_n;
    assign hdmi_tx_p = vga_if.hdmi_tx_p;

    // Internal status for simulation/debug.
    assign display_error = reader_if.error;
    assign display_underflow = bank_if.underflow;

    // ========================================
    //  DDR CALIBRATION DEBUG (Vivado BASIC: one RTL ILA, five probes)
    // ========================================
    // Global synthesis of the BD is required for these downward RTL references.
    // No generated MIG source is modified. All observation is passive.
    if (ENABLE_DDR_CALIBRATION_ILA) begin : g_ddr_calibration_debug
        logic [15:0] debug_status;
        logic [31:0] debug_flags, sampled_flags;
        logic [6:0] sampled_state;
        logic [15:0] sampled_count;
        logic sampled_valid;
`define DDR_DEBUG_MIG ddr3_subsystem.ddr3_subsystem_i.mig_7series_0.u_ddr3_subsystem_mig_7series_0_0_mig
`define DDR_DEBUG_CALIB `DDR_DEBUG_MIG.u_memc_ui_top_axi.mem_intfc0.ddr_phy_top0.u_ddr_calib_top
`define DDR_DEBUG_INIT `DDR_DEBUG_CALIB.u_ddr_phy_init
        assign debug_flags[0] = `DDR_DEBUG_INIT.mem_init_done_r;
        assign debug_flags[1] = `DDR_DEBUG_CALIB.pi_calib_done;
        assign debug_flags[2] = `DDR_DEBUG_CALIB.pi_phase_locked_all;
        assign debug_flags[3] = `DDR_DEBUG_CALIB.pi_dqs_found_done;
        assign debug_flags[4] = `DDR_DEBUG_CALIB.wrlvl_done;
        assign debug_flags[5] = `DDR_DEBUG_CALIB.oclkdelay_calib_done;
        assign debug_flags[6] = `DDR_DEBUG_CALIB.mpr_rdlvl_done;
        assign debug_flags[7] = `DDR_DEBUG_CALIB.rdlvl_stg1_done;
        assign debug_flags[8] = `DDR_DEBUG_CALIB.wrcal_done;
        assign debug_flags[9] = `DDR_DEBUG_INIT.prbs_rdlvl_done;
        assign debug_flags[10] = `DDR_DEBUG_CALIB.wrlvl_err;
        assign debug_flags[11] = `DDR_DEBUG_CALIB.pi_dqs_found_err;
        assign debug_flags[12] = `DDR_DEBUG_CALIB.mpr_rdlvl_err;
        assign debug_flags[13] = `DDR_DEBUG_CALIB.rdlvl_err;
        assign debug_flags[14] = `DDR_DEBUG_CALIB.wrcal_pat_err;
        assign debug_flags[15] = `DDR_DEBUG_INIT.pi_phase_locked_err;
        assign debug_flags[16] = `DDR_DEBUG_INIT.pi_phaselock_start;
        assign debug_flags[17] = `DDR_DEBUG_INIT.pi_dqs_found_start;
        assign debug_flags[18] = `DDR_DEBUG_INIT.wr_lvl_start;
        assign debug_flags[19] = `DDR_DEBUG_INIT.wrcal_start;
        assign debug_flags[20] = `DDR_DEBUG_INIT.rdlvl_stg1_start;
        assign debug_flags[21] = `DDR_DEBUG_INIT.mpr_rdlvl_start;
        assign debug_flags[22] = `DDR_DEBUG_INIT.prbs_rdlvl_start;
        assign debug_flags[23] = `DDR_DEBUG_INIT.oclkdelay_calib_start;
        assign debug_flags[24] = `DDR_DEBUG_INIT.complex_oclkdelay_calib_start;
        assign debug_flags[25] = `DDR_DEBUG_INIT.phy_if_empty;
        assign debug_flags[26] = `DDR_DEBUG_INIT.cnt_pwron_reset_done_r;
        assign debug_flags[27] = `DDR_DEBUG_INIT.cnt_pwron_cke_done_r;
        assign debug_flags[28] = `DDR_DEBUG_INIT.cnt_dllk_zqinit_done_r;
        assign debug_flags[29] = `DDR_DEBUG_INIT.cnt_txpr_done_r;
        assign debug_flags[30] = `DDR_DEBUG_CALIB.rd_data_offset_cal_done;
        assign debug_flags[31] = `DDR_DEBUG_CALIB.ck_addr_cmd_delay_done;

        (* KEEP_HIERARCHY = "TRUE" *)
        ddr3_calibration_monitor calibration_monitor (
            .debug_clk(clk_100mhz),
            .ui_clk(ui_clk),
            .reset(reset_request),
            .async_status({clock_locked, reset_request, display_ui_reset_n,
                           display_pixel_reset_n, display_underflow, display_error,
                           memory_error, 1'b0,
                           ddr_reset_n,
                           ddr3_subsystem.ddr3_subsystem_i.mig_7series_0.ui_clk_sync_rst,
                           ddr3_subsystem.ddr3_subsystem_i.mig_7series_0.sys_rst,
                           ddr3_subsystem.ddr3_subsystem_i.clk_wiz_0_locked,
                           `DDR_DEBUG_MIG.iodelay_ctrl_rdy[0],
                           ddr3_subsystem.ddr3_subsystem_i.mig_7series_0.mmcm_locked,
                           `DDR_DEBUG_MIG.pll_locked, init_calib_complete}),
            .calibration_flags(debug_flags),
            .calibration_state(`DDR_DEBUG_INIT.init_state_r),
            .status(debug_status),
            .sample_flags(sampled_flags),
            .sample_state(sampled_state),
            .sample_count(sampled_count),
            .sample_valid(sampled_valid)
        );

        ddr_calibration_ila calibration_ila (
            .clk(clk_100mhz),
            .probe0(debug_status),
            .probe1(sampled_flags),
            .probe2(sampled_state),
            .probe3(sampled_count),
            .probe4(sampled_valid)
        );
`undef DDR_DEBUG_INIT
`undef DDR_DEBUG_CALIB
`undef DDR_DEBUG_MIG
    end

    // ========================================
    //  Seven Segment Display Clock Counter
    // ========================================

    logic [3:0] digit0, digit1, digit2, digit3;
    logic [3:0] digit4, digit5, digit6, digit7;

    logic [15:0] active_digit_d1;
    logic [15:0] active_digit_d0;
    logic [1:0] current_digit_sel1;
    logic [1:0] current_digit_sel0;

    assign active_digit_d1 = {digit0, digit1, digit2, digit3};
    assign active_digit_d0 = {digit4, digit5, digit6, digit7};

    logic tick;

    counter_clock_div counter_clock_div (
        .clk(cpu_clk),
        .reset(reset_pipe[1]),
        .tick(tick)
    );  

    clock_counter counter_inst (
        .clk(cpu_clk),
        .reset(reset_pipe[1]),
        .enable(tick),
        .digit0(digit0),
        .digit1(digit1),
        .digit2(digit2),
        .digit3(digit3),
        .digit4(digit4),
        .digit5(digit5),
        .digit6(digit6),
        .digit7(digit7)
    );

    bcd_anode refresh_anode1 (
        .clk(cpu_clk),
        .reset(reset_pipe[1]),
        .anode(anode1),
        .current_digit_sel(current_digit_sel1)
    );

    bcd_anode refresh_anode0 (
        .clk(cpu_clk),
        .reset(reset_pipe[1]),
        .anode(anode0),
        .current_digit_sel(current_digit_sel0)
    );

    bcd_cathode decoder_d1 (
        .digit(active_digit_d1[current_digit_sel1 * 4 +: 4]),
        .cathode(cathode1)
    );

    bcd_cathode decoder_d0 (
        .digit(active_digit_d0[current_digit_sel0 * 4 +: 4]),
        .cathode(cathode0)
    );


endmodule : top
