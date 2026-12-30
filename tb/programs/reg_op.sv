`timescale 1ns/1ps

module RegOp;

    logic clk;
    logic reset;

    logic [31:0] expected [0:31];
    int unsigned i;
    int unsigned errors;

    initial begin
        expected[1]  = 32'h00001001;
        expected[2]  = 32'h00002000;
        expected[3]  = 32'h00003000;
        expected[4]  = 32'h00004000;
        expected[5]  = 32'h00005000;
        expected[6]  = 32'h00006000;
        expected[7]  = 32'h00007000;
        expected[8]  = 32'h00008000;
        expected[9]  = 32'h00009000;

        expected[10] = 32'h00001001;
        expected[11] = 32'hFFFFEFFF;
        expected[12] = 32'h00001001;
        expected[14] = 32'h00009001;
        expected[15] = 32'h00001000;
        expected[16] = 32'h00004000;
        expected[17] = 32'h00001000;
        expected[18] = 32'h00001000;
        expected[19] = 32'h00000001;
        expected[20] = 32'h00000001;
    end

    logic ui_clk, ddr_reset_n, init_calib_complete;
    logic req_valid, req_ready, req_write, rsp_valid, rsp_ready, rsp_error, memory_error;
    logic [23:0] req_word_addr;
    logic [63:0] req_wdata, rsp_rdata;
    logic [7:0] req_wstrb;

    cpu test_cpu (
        .clk(clk),
        .reset(reset),
        .ui_clk(ui_clk),
        .ddr_reset_n(ddr_reset_n),
        .init_calib_complete(init_calib_complete),
        .req_valid(req_valid),
        .req_ready(req_ready),
        .req_write(req_write),
        .req_word_addr(req_word_addr),
        .req_wdata(req_wdata),
        .req_wstrb(req_wstrb),
        .rsp_valid(rsp_valid),
        .rsp_ready(rsp_ready),
        .rsp_rdata(rsp_rdata),
        .rsp_error(rsp_error),
        .memory_error(memory_error)
    );

    cpu_ddr_test_memory test_memory (.*);

    // Initialize the four instruction banks from the original byte image.
    logic [7:0] program_bytes [0:2047];
    initial begin
        foreach(program_bytes[i]) program_bytes[i] = 0;
        $readmemh("C:/Users/jance/Documents/Github/RiscV-SoC/tb/programs/cpu_test_reg_op.hex", program_bytes, 0, 83);
        // Remain at the end while waiting for delayed DDR transactions.
        program_bytes[84] = 8'h6f; // jal x0, 0
        for(int i=0; i<512; i++) begin
            test_cpu.instruction_memory.g_bank[0].ram.memory[i] = program_bytes[4*i];
            test_cpu.instruction_memory.g_bank[1].ram.memory[i] = program_bytes[4*i+1];
            test_cpu.instruction_memory.g_bank[2].ram.memory[i] = program_bytes[4*i+2];
            test_cpu.instruction_memory.g_bank[3].ram.memory[i] = program_bytes[4*i+3];
        end
    end


    always #5 clk = ~clk;

    initial begin
        clk = 1'b0;

        $dumpfile("reg_op.vcd");
        $dumpvars(1, RegOp);

        reset = 1'b1;

        @(posedge clk); #1;

        reset = 1'b0;

        repeat(1000) @(posedge clk);
        @(negedge clk);

        errors = 0;

        for (i = 0; i < 21; i = i + 1) begin
            if (i != 0 && i != 12 && test_cpu.register_file.register_file[i] !== expected[i]) begin
                errors = errors + 1;
                $display("FAIL AT R%0d: expected %08h, got %08h",
                        i,
                        expected[i],
                        test_cpu.register_file.register_file[i]);
            end
        end

        if (errors == 0)
            $display("PASS: Register-Register Operations test");
        else
            $display("FAIL: %0d register mismatches", errors);

        $finish;

    end

endmodule