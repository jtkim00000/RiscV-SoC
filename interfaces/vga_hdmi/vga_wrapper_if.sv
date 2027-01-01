interface vga_wrapper_if #(
    parameter int NX = 64,
    parameter int NY = 64,
    parameter int COL_WIDTH = (NX > 1) ? $clog2(NX) : 1,
    parameter int ROW_WIDTH = (NY > 1) ? $clog2(NY) : 1,
    parameter int ADDR_WIDTH =
        (NX * NY > 1) ? $clog2(NX * NY) : 1
) (input bit clk);

    logic clk_25MHz;
    logic clk_125MHz;
    logic clock_locked;
	logic reset;
	logic hdmi_clk_n;
	logic hdmi_clk_p;
	logic [2:0] hdmi_tx_n;
	logic [2:0] hdmi_tx_p;
    logic [ADDR_WIDTH-1:0] read_address;
    logic read_enable;
    logic [23:0] rgb;
    // rgb_valid accompanies the synchronous buffer result, one pixel clock late.
    logic rgb_valid;
    logic [COL_WIDTH-1:0] cell_column;
    logic row_prepare;
    logic [ROW_WIDTH-1:0] prepare_row;
    logic row_done;

    modport DUT (
        input clk_25MHz, clk_125MHz, clock_locked, reset, rgb, rgb_valid,
        output hdmi_clk_n, hdmi_clk_p, hdmi_tx_n, hdmi_tx_p, read_address, read_enable,
        cell_column, row_prepare, prepare_row, row_done
    );

endinterface : vga_wrapper_if