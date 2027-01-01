`timescale 1ns/1ps
module display_system_tb;
    bit clk=0,reset_btn=1;
    always #5 clk=~clk;
    top #(.VIDEO_NX(64), .VIDEO_NY(48), .PROGRAM_INIT_FILE(""), .REQUIRE_PROGRAM_INIT(1'b0), .ENABLE_DDR_CALIBRATION_ILA(1'b0)) dut(.clk(clk),.reset_btn(reset_btn),.sys_clk_p(clk),.sys_clk_n(~clk));
    function automatic logic [31:0] instruction(int word_addr);
        case(word_addr)
            0: return 32'h000080b7;
            1: return 32'h00100113;
            2: return 32'h0020a023;
            3: return 32'h0000a183;
            4: return 32'h00110113;
            5: return 32'hff5ff06f;
            default: return 32'h00000013;
        endcase
    endfunction
    // Simulation program loading only; hardware ROM contents are unchanged.
    for(genvar bank=0;bank<4;bank++) begin : init_program
        initial begin
            logic [31:0] word_data;
            for(int w=0;w<$size(dut.cpu.instruction_memory.g_bank[bank].ram.memory);w++) begin
                word_data=instruction(w);
                dut.cpu.instruction_memory.g_bank[bank].ram.memory[w]=word_data[bank*8+:8];
            end
        end
    end

    int bank_state[2]='{0,0}; // 0 free, 1 filling, 2 published, 3 pixel-owned
    int initial_tokens=0;
    int pixel_checks=0, sync_checks=0, row_publications=0, bank_returns=0;
    int cpu_writes=0,cpu_reads=0,cpu_responses=0,display_requests=0,contention=0;
    int epoch_cpu_writes=0;
    logic [31:0] last_cpu_store=0;
    bit cpu_read_pending=0;
    bit expect_underflow=0;

    // Monitor UI-side notifications, DDR contention, and CPU load/store results.
    always @(posedge dut.ui_clk) begin
        if(dut.display_reset_request || !dut.display_ui_reset_n || !dut.display_pixel_reset_n) begin
            bank_state[0]=0;bank_state[1]=0;initial_tokens=0;
            epoch_cpu_writes=0;last_cpu_store=0;cpu_read_pending=0;
        end else begin
            if(dut.memory_error || dut.display_error) $fatal(1,"Unexpected CPU/display memory error");
            if(dut.free_bank_if.read_valid && dut.free_bank_if.read_ready) begin
                if(bank_state[dut.reader_if.free_bank]!=0) $fatal(1,"Filling bank without ownership");
                bank_state[dut.reader_if.free_bank]=1;
            end
            if(dut.buffer_if.write_enable && bank_state[dut.buffer_if.write_bank]!=1)
                $fatal(1,"BRAM write without fill ownership");
            if(dut.reader_if.row_valid && dut.reader_if.row_ready) begin
                if(bank_state[dut.reader_if.row_bank]!=1) $fatal(1,"Publishing unowned bank");
                bank_state[dut.reader_if.row_bank]=2;row_publications++;
            end
            if(dut.arbiter_if.cpu_req_valid && dut.arbiter_if.display_req_valid) contention++;
            if(dut.reader_if.req_valid && dut.reader_if.req_ready) begin
                if(dut.reader_if.req_write || dut.reader_if.req_word_addr<24'h800 || dut.reader_if.req_word_addr>=24'he00)
                    $fatal(1,"Display request outside framebuffer");
                display_requests++;
            end
            if(dut.arbiter_if.cpu_req_valid && dut.arbiter_if.cpu_req_ready) begin
                if(dut.arbiter_if.cpu_req_word_addr!=24'h1000) $fatal(1,"CPU scratch address mismatch");
                cpu_read_pending=!dut.arbiter_if.cpu_req_write;
                if(dut.arbiter_if.cpu_req_write) begin
                    epoch_cpu_writes++;cpu_writes++;
                    if(dut.arbiter_if.cpu_req_wstrb!=8'h0f || dut.arbiter_if.cpu_req_wdata[31:0]!==32'(epoch_cpu_writes))
                        $fatal(1,"CPU store data/strobes mismatch");
                    last_cpu_store=dut.arbiter_if.cpu_req_wdata[31:0];
                end else cpu_reads++;
            end
            if(dut.arbiter_if.cpu_rsp_valid && dut.arbiter_if.cpu_rsp_ready) begin
                cpu_responses++;
                if(dut.arbiter_if.cpu_rsp_error) $fatal(1,"CPU response error");
                if(cpu_read_pending && dut.arbiter_if.cpu_rsp_rdata[31:0]!==last_cpu_store)
                    $fatal(1,"CPU load readback mismatch under display contention");
            end
        end
    end

    // Check pixel-side token ownership and the one-clock BRAM/RGB/sync alignment.
    always @(posedge dut.clk_25MHz) begin : check_pixel
        int x,y,row,col;
        logic [23:0] expected_rgb;
        bit reading,expected_hsync,expected_vsync;
        if(!dut.display_pixel_reset_n || !dut.display_ui_reset_n) begin
            bank_state[0]=0;bank_state[1]=0;initial_tokens=0;
        end else begin
            if(dut.ready_row_if.read_valid && dut.ready_row_if.read_ready) begin
                if(bank_state[dut.bank_if.row_bank]!=2) $fatal(1,"Displaying a bank before publication");
                bank_state[dut.bank_if.row_bank]=3;
            end
            if(dut.free_bank_if.write_valid && dut.free_bank_if.write_ready) begin
                if(initial_tokens<2) begin
                    if(dut.bank_if.free_bank!=initial_tokens) $fatal(1,"Wrong initial free token");
                    initial_tokens++;
                end else begin
                    if(bank_state[dut.bank_if.free_bank]!=3) $fatal(1,"Returning an unowned bank");
                    bank_state[dut.bank_if.free_bank]=0;bank_returns++;
                end
            end
            if(dut.display_underflow && !expect_underflow) $fatal(1,"Missed row deadline");
            x=int'(dut.vga.scan_x);y=int'(dut.vga.scan_y);
            reading=dut.buffer_if.read_enable;
            if(reading && bank_state[dut.buffer_if.read_bank]!=3) $fatal(1,"Pixel read without ownership");
            row=y/10;col=x/10;
            expected_rgb=24'((row<<16)|(col<<8)|(row^col));
            expected_hsync=!(x>=656 && x<752);
            expected_vsync=!(y>=490 && y<492);
            #1ps;
            if(dut.vga.hsync_d!==expected_hsync || dut.vga.vsync_d!==expected_vsync)
                $fatal(1,"Video synchronization lost during memory stall");
            sync_checks++;
            if(reading) begin
                if(!dut.vga_if.rgb_valid || {dut.vga.red,dut.vga.green,dut.vga.blue}!==expected_rgb)
                    $fatal(1,"RGB/BRAM alignment mismatch at x=%0d y=%0d",x,y);
                pixel_checks++;
            end else if({dut.vga.red,dut.vga.green,dut.vga.blue}!==24'd0)
                $fatal(1,"Invalid/underflow pixel was not black");
        end
    end

    initial begin
        #1us;@(negedge clk);reset_btn=0;
        wait(dut.display_pixel_reset_n);
        repeat(800*525*2) @(negedge dut.clk_25MHz);
        if(pixel_checks<307200 || row_publications<48 || cpu_writes<10 || cpu_reads<10 || contention==0)
            $fatal(1,"Missing full-frame, CPU, or contention activity");
        $display("PASS: full DDR framebuffer frame, CPU contention, row deadlines, RGB and sync alignment");
        // Deliberately violate the row deadline by stopping wrapper responses.
        expect_underflow=1;
        dut.ddr3_subsystem.pause_responses=1;
        repeat(800*35) @(negedge dut.clk_25MHz);
        if(!dut.display_underflow) $fatal(1,"Missing underflow for stalled DDR");
        $display("PASS: forced DDR delay causes sticky underflow and black output while sync continues");
        reset_btn=1;
        #1us;
        dut.ddr3_subsystem.pause_responses=0;
        @(negedge clk);reset_btn=0;
        expect_underflow=0;
        wait(dut.display_pixel_reset_n);
        begin
            int before_pixels;
            before_pixels=pixel_checks;
            repeat(800*525+1600) @(negedge dut.clk_25MHz);
            if(pixel_checks<=before_pixels || dut.display_underflow) $fatal(1,"Display did not recover after coordinated reset");
        end
        $display("PASS: reset flushes ownership/transactions and display resumes from row zero");
        $display("SYSTEM_SUMMARY: pixels=%0d sync_checks=%0d rows=%0d bank_returns=%0d CPU stores/loads=%0d/%0d CPU responses=%0d display_requests=%0d contention_cycles=%0d",pixel_checks,sync_checks,row_publications,bank_returns,cpu_writes,cpu_reads,cpu_responses,display_requests,contention);
        $display("PASS: integrated display system");
        $finish;
    end
    initial begin #60ms;$fatal(1,"System test timeout");end
endmodule : display_system_tb
