module pixel_mapper_tb_top;
    timeunit 1ns;
    timeprecision 1ps;

    import uvm_pkg::*;
    import pixel_mapper_tb_pkg::*;

    bit clk;
    always #10ns clk = ~clk;

    pixel_mapper_if #(64, 64) pixel_mapper_if0 (clk);
    pixel_mapper #(.NX(64), .NY(64)) dut0 (
        .x_pix(pixel_mapper_if0.x_pix),
        .y_pix(pixel_mapper_if0.y_pix),
        .cell_valid(pixel_mapper_if0.cell_valid),
        .cell_address(pixel_mapper_if0.cell_address)
    );

    initial begin
        pixel_mapper_if0.x_pix = '0;
        pixel_mapper_if0.y_pix = '0;

        uvm_config_db#(virtual pixel_mapper_if #(64, 64).TEST)::set(null, "uvm_test_top.m_top_env.m_agent.m_driver", "vif", pixel_mapper_if0);
        uvm_config_db#(virtual pixel_mapper_if #(64, 64).MONITOR)::set(null, "uvm_test_top.m_top_env.m_agent.m_monitor", "vif", pixel_mapper_if0);

        run_test("pixel_mapper_test");
    end

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(1, pixel_mapper_tb_top.dut0);
    end

endmodule : pixel_mapper_tb_top
