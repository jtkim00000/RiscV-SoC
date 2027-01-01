`timescale 1ns / 1ps

module vga_wrapper (vga_wrapper_if.DUT vga_if);

	logic hsync, vsync, video_active;
	logic [7:0] red, green, blue;
	logic [9:0] x_pix, y_pix;
    logic [9:0] scan_x, scan_y;
	logic [vga_if.ADDR_WIDTH-1:0] cell_address;
	logic cell_valid;
    logic hsync_d, vsync_d, video_active_d, cell_valid_d;

    assign red = (video_active_d && cell_valid_d && vga_if.rgb_valid) ? vga_if.rgb[23:16] : 8'h00;
	assign green = (video_active_d && cell_valid_d && vga_if.rgb_valid) ? vga_if.rgb[15:8] : 8'h00;
    assign blue = (video_active_d && cell_valid_d && vga_if.rgb_valid) ? vga_if.rgb[7:0] : 8'h00;

	assign vga_if.read_address = cell_address;
	// read_enable is the current pixel's request; RGB/valid return one clock later.
    display_pixel_timing #(
        .NX(vga_if.NX), .NY(vga_if.NY),
        .COL_WIDTH(vga_if.COL_WIDTH), .ROW_WIDTH(vga_if.ROW_WIDTH)
    ) display_timing (
        .reset(vga_if.reset), .scan_x(scan_x), .scan_y(scan_y),
        .cell_read_enable(vga_if.read_enable), .cell_column(vga_if.cell_column),
        .row_prepare(vga_if.row_prepare), .prepare_row(vga_if.prepare_row),
        .row_done(vga_if.row_done)
    );

	pixel_mapper #(
        .NX(vga_if.NX),
        .NY(vga_if.NY),
        .ADDR_WIDTH(vga_if.ADDR_WIDTH)
    ) pixel_mapper (
		.x_pix(x_pix),
		.y_pix(y_pix),
		.cell_valid(cell_valid),
		.cell_address(cell_address)
	);

	vga_sync vga (
		.clk(vga_if.clk_25MHz),
		.reset(vga_if.reset),
		.hsync(hsync),
		.vsync(vsync),
		.video_active(video_active),
		.px(x_pix),
		.py(y_pix),
        .scan_x(scan_x),
        .scan_y(scan_y)
	);

    // The RGB source returns data one pixel clock after read_enable/read_address.
    // Delay sync and region flags by the same amount; RGB is already delayed by RAM.
    always_ff @(posedge vga_if.clk_25MHz) begin
        if (vga_if.reset) begin
            hsync_d <= 1'b1;
            vsync_d <= 1'b1;
            video_active_d <= 1'b0;
            cell_valid_d <= 1'b0;
        end
        else begin
            hsync_d <= hsync;
            vsync_d <= vsync;
            video_active_d <= video_active;
            cell_valid_d <= cell_valid;
        end
    end

	hdmi_tx_0 vga_to_hdmi (
		.pix_clk(vga_if.clk_25MHz),
		.pix_clkx5(vga_if.clk_125MHz),
		.pix_clk_locked(vga_if.clock_locked),
		.rst(vga_if.reset),
		.red(red),
		.green(green),
		.blue(blue),
		.hsync(hsync_d),
		.vsync(vsync_d),
		.vde(video_active_d),
		.TMDS_CLK_P(vga_if.hdmi_clk_p),
		.TMDS_CLK_N(vga_if.hdmi_clk_n),
		.TMDS_DATA_P(vga_if.hdmi_tx_p),
		.TMDS_DATA_N(vga_if.hdmi_tx_n)
	);

endmodule : vga_wrapper