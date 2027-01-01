`timescale 1ns/1ps
module InstructionCapacity;
    localparam string IMAGE = "C:/Users/jance/Documents/Github/RiscV-SoC/tb/programs/instruction_capacity.hex";
    bit clk=0, reset=1;
    always #5 clk=~clk;
    sram_if large_if (.clk(clk));
    sram_if small_if (.clk(clk));
    sram #(.SIZE_BYTES(8192), .INIT_FILE(IMAGE)) large_memory (large_if.DUT);
    sram small_memory (small_if.DUT);
    logic memory_error;
    cpu #(.INIT_FILE(IMAGE)) test_cpu (
        .clk(clk), .reset(reset), .ui_clk(clk), .ddr_reset_n(1'b1),
        .init_calib_complete(1'b1), .req_ready(1'b1), .rsp_valid(1'b0),
        .rsp_rdata(64'd0), .rsp_error(1'b0), .memory_error(memory_error)
    );
    task automatic check_large(input logic [31:0] address, expected);
        large_if.addr=address;
        #1;
        if(large_if.read_data!==expected)
            $fatal(1,"8 KiB address %08h expected %08h got %08h",address,expected,large_if.read_data);
    endtask
    task automatic write_large(input logic [31:0] address, data);
        @(negedge clk);
        large_if.addr=address; large_if.write_data=data; large_if.write_enable=1;
        @(negedge clk);
        large_if.write_enable=0;
        check_large(address,data);
    endtask
    initial begin
        large_if.write_enable=0; large_if.sz=0; large_if.num_bytes=3;
        large_if.addr=0; large_if.write_data=0;
        small_if.write_enable=0; small_if.sz=0; small_if.num_bytes=3;
        small_if.addr=0; small_if.write_data=0;
        #1;
        if($size(large_memory.g_bank[0].ram.memory)!=2048 ||
           $size(small_memory.g_bank[0].ram.memory)!=512)
            $fatal(1,"Incorrect per-instance bank capacity");
        check_large('h0,32'h0010006f);
        check_large('h800,32'h00100093);
        check_large('h1000,32'h00208093);
        check_large('h1ff8,32'h00408093);
        check_large('h1ffc,32'h0000006f);
        check_large('h7fc,32'h00000013);
        check_large('hffc,32'h00000013);
        check_large('h1ff4,32'h00000013);
        $display("PASS: distinct instruction words above 2 KiB/4 KiB and at the end of 8 KiB; NOP padding intact");

        write_large('h7ff,32'ha1b2c3d4);
        check_large('h800,32'h00a1b2c3);
        check_large('h0,32'h0010006f);
        write_large('h1fff,32'h11223344);
        check_large('h0,32'h00112233);
        $display("PASS: unaligned bank carry crosses the old 2 KiB boundary; wrapping occurs only at 8 KiB");

        @(negedge clk);
        small_if.write_enable=1; small_if.write_data=32'h12345678;
        @(negedge clk);
        small_if.write_enable=0; small_if.addr='h800;
        #1;
        if(small_if.read_data!==32'h12345678) $fatal(1,"Default 2 KiB SRAM compatibility changed");
        $display("PASS: general SRAM retains its original 2 KiB default");

        reset=0;
        repeat(100) @(negedge clk);
        if(test_cpu.register_file.register_file[1]!==32'd7 || memory_error!==0)
            $fatal(1,"CPU failed to execute beyond the old instruction-memory limit");
        if(test_cpu.instruction_memory.SIZE_BYTES!=8192) $fatal(1,"CPU instruction memory is not 8 KiB");
        $display("PASS: CPU executes jumps through 0x800 and 0x1000 to 0x1ff8/0x1ffc, x1=7");
        $finish;
    end
    initial begin #10000; $fatal(1,"Instruction capacity timeout"); end
endmodule
