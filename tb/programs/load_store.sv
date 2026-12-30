`timescale 1ns/1ps

module LoadStore;

    logic clk;
    logic reset;

    logic [31:0] expected [0:31];
    int unsigned i;
    int unsigned errors;

    initial begin
        expected[1]  = 32'hFFFFFFFF;
        expected[2]  = 32'hFFFFFFFE;
        expected[3]  = 32'hFFFFFFFD;
        expected[4]  = 32'h00000001;
        expected[5]  = 32'h0000000A;
        expected[6]  = 32'h00000014;
        expected[7]  = 32'h00000000;
        expected[8]  = 32'h00000000;
        expected[9]  = 32'h00000000;

        expected[10] = 32'hFFFFFFFF;
        expected[11] = 32'hFFFFFFFE;
        expected[12] = 32'hFFFFFFFD;
        expected[13] = 32'h000000FF;
        expected[14] = 32'h0000FFFE;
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
        $readmemh("C:/Users/jance/Documents/Github/RiscV-SoC/tb/programs/cpu_test_load_store.hex", program_bytes, 0, 91);
        // Remain at the end while waiting for delayed DDR transactions.
        program_bytes[92] = 8'h6f; // jal x0, 0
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

        $dumpfile("load_store.vcd");
        $dumpvars(1, LoadStore);

        reset = 1'b1;

        @(posedge clk); #1;

        reset = 1'b0;

        repeat(1000) @(posedge clk);
        @(negedge clk);

        errors = 0;

        for (i = 0; i < 15; i = i + 1) begin
            if (i != 0 && test_cpu.register_file.register_file[i] !== expected[i]) begin
                errors = errors + 1;
                $display("FAIL AT R%0d: expected %08h, got %08h",
                        i,
                        expected[i],
                        test_cpu.register_file.register_file[i]);
            end
        end

        if (errors == 0)
            $display("PASS: Load and Store test");
        else
            $display("FAIL: %0d register mismatches", errors);

        $finish;

    end

endmodule : LoadStore