`timescale 1ns/1ps
module ProgramImage;
    localparam string IMAGE = "C:/Users/jance/Documents/Github/RiscV-SoC/showcase_programs/machine_code/counter.hex";
    bit clk = 0, reset = 1;
    always #5 clk = ~clk;

    sram_if mem_if (.clk(clk));
    sram #(.INIT_FILE(IMAGE)) initialized_memory (mem_if.DUT);

    logic memory_error;
    cpu #(.INIT_FILE(IMAGE)) test_cpu (
        .clk(clk), .reset(reset), .ui_clk(clk),
        .ddr_reset_n(1'b1), .init_calib_complete(1'b1),
        .req_ready(1'b1), .rsp_valid(1'b0), .rsp_rdata(64'd0),
        .rsp_error(1'b0), .memory_error(memory_error)
    );

    // Existing per-bank byte initialization remains compatible.
    logic [8:0] legacy_addr;
    logic [7:0] legacy_data;
    byte_ram #(.INIT_FILE("C:/Users/jance/Documents/Github/RiscV-SoC/tb/programs/cpu_test_auipc.hex")) legacy_bank (
        .clk(clk), .write_enable(1'b0), .addr(legacy_addr),
        .write_data(8'd0), .read_data(legacy_data)
    );

    task automatic check_word(input logic [31:0] address, expected);
        mem_if.addr = address;
        mem_if.num_bytes = 2'b11;
        #1;
        if (mem_if.read_data !== expected)
            $fatal(1, "Image read %08h: expected %08h, got %08h", address, expected, mem_if.read_data);
    endtask

    initial begin
        mem_if.write_enable = 0;
        mem_if.write_data = 0;
        mem_if.sz = 0;
        legacy_addr = 0;
        #1;
        if (legacy_data !== 8'hb7) $fatal(1, "Legacy byte initialization failed");
        legacy_addr = 4;
        #1;
        if (legacy_data !== 8'h97) $fatal(1, "Legacy byte order changed");

        check_word(0, 32'h00000093);
        check_word(4, 32'h00108093);
        check_word(8, 32'hffdff06f);
        check_word(12, 32'h00000013);
        check_word(2044, 32'h00000013);
        check_word(3, 32'h10809300);
        check_word(7, 32'hdff06f00);
        $display("PASS: one readmemh image initializes all four banks, little-endian fetch, NOP padding and legacy bank files");

        @(negedge clk);
        mem_if.addr = 3;
        mem_if.write_data = 32'ha1b2c3d4;
        mem_if.write_enable = 1;
        @(negedge clk);
        mem_if.write_enable = 0;
        check_word(3, 32'ha1b2c3d4);
        $display("PASS: initialized SRAM retains unaligned clocked writes across bank rows");

        repeat(4) @(negedge clk);
        reset = 0;
        repeat(160) @(negedge clk);
        if ($isunknown(test_cpu.register_file.register_file[1]) || test_cpu.register_file.register_file[1] < 5)
            $fatal(1, "CPU did not execute the directly loaded program");
        if (memory_error !== 0) $fatal(1, "Unexpected CPU memory error");
        $display("PASS: CPU executes directly baked image; x1=%0d", test_cpu.register_file.register_file[1]);
        $finish;
    end
    initial begin #10000; $fatal(1, "Timeout"); end
endmodule
