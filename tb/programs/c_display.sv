`timescale 1ns/1ps
module CDisplay;
    bit clk=0, reset_btn=1;
    always #5 clk=~clk;
    top #(
        .VIDEO_NX(64), .VIDEO_NY(48),
        .PROGRAM_INIT_FILE("C:/Users/jance/Documents/Github/RiscV-SoC/showcase_programs/machine_code/display_gradient.hex"),
        .ENABLE_DDR_CALIBRATION_ILA(1'b0)
    ) dut (.clk(clk), .reset_btn(reset_btn), .sys_clk_p(clk), .sys_clk_n(~clk));

    int unsigned halt_pc;
    int framebuffer_stores=0, framebuffer_loads=0, pixels=0;
    bit check_pixels=0;

    function automatic logic [31:0] expected_cell(int row, int col);
        if (row==0 || col==0 || row==47 || col==63) return 32'h00ffffff;
        return ((col<<2)<<16) | ((row*5)<<8) | ((col^row)<<2);
    endfunction

    always @(posedge dut.ui_clk) begin
        if (dut.memory_error || dut.display_error) $fatal(1,"CPU/display memory error");
        if (dut.arbiter_if.cpu_req_valid && dut.arbiter_if.cpu_req_ready &&
            dut.arbiter_if.cpu_req_word_addr>=24'h800 && dut.arbiter_if.cpu_req_word_addr<24'he00) begin
            if (dut.arbiter_if.cpu_req_write) framebuffer_stores++;
            else framebuffer_loads++;
        end
    end

    always @(posedge dut.clk_25MHz) begin
        if (check_pixels) begin
            int x,y;
            logic [23:0] expected_rgb;
            x=int'(dut.vga.scan_x); y=int'(dut.vga.scan_y);
            if (x<640 && y<480) begin
                expected_rgb=24'(expected_cell(y/10,x/10));
                #1ps;
                if (!dut.vga_if.rgb_valid || {dut.vga.red,dut.vga.green,dut.vga.blue}!==expected_rgb)
                    $fatal(1,"C-generated display RGB mismatch x=%0d y=%0d valid=%b actual=%06h expected=%06h reading=%b state=%0d underflow=%b",x,y,dut.vga_if.rgb_valid,{dut.vga.red,dut.vga.green,dut.vga.blue},expected_rgb,dut.buffer_if.read_enable,dut.bank_controller.state,dut.display_underflow);
                pixels++;
            end
        end
    end

    initial begin
        if (!$value$plusargs("HALT_PC=%h",halt_pc)) $fatal(1,"Provide linked _halt address with +HALT_PC");
        // Make the initial framebuffer different from every expected C output.
        #1;
        for (int address='h4000; address<'h7000; address++)
            dut.ddr3_subsystem.memory[address]=8'h55;
        #1us; @(negedge clk); reset_btn=0;
        // Count retired halt instructions, avoiding speculative fetch at _halt.
        repeat(5) begin
            do @(negedge dut.cpu_clk);
            while (!(dut.cpu.mem_wb_if.Instr_W==32'h0000006f &&
                     dut.cpu.mem_wb_if.PC_Plus_4_W==halt_pc+4));
        end
        for(int row=0;row<48;row++) for(int col=0;col<64;col++) begin
            logic [31:0] actual;
            for(int lane=0;lane<4;lane++)
                actual[lane*8+:8]=dut.ddr3_subsystem.memory['h4000+4*(row*64+col)+lane];
            if(actual!==expected_cell(row,col))
                $fatal(1,"Compiled C framebuffer mismatch row=%0d col=%0d: expected %08h got %08h",row,col,expected_cell(row,col),actual);
        end
        if(framebuffer_stores!=3072 || framebuffer_loads<1)
            $fatal(1,"Missing compiled C stores/readback: stores=%0d loads=%0d",framebuffer_stores,framebuffer_loads);
        $display("PASS: compiled C writes all 3072 framebuffer cells, reads back DDR, and returns to the bare-metal halt loop");

        // Initial row buffers can predate C's writes. Display one whole frame
        // to return/refill both banks, then check the next complete frame.
        repeat(2) begin
            do @(negedge dut.clk_25MHz); while(!(dut.vga.scan_x==0 && dut.vga.scan_y==480));
            do @(negedge dut.clk_25MHz); while(!(dut.vga.scan_x==0 && dut.vga.scan_y==0));
        end
        check_pixels=1;
        repeat(800*525) @(negedge dut.clk_25MHz);
        check_pixels=0;
        if(pixels!=307200 || dut.display_underflow) $fatal(1,"Incomplete frame or underflow: %0d pixels",pixels);
        $display("PASS: all 307200 output pixels match the compiled C bordered color gradient");
        $display("C_DISPLAY_SUMMARY: stores=%0d loads=%0d pixels=%0d halt_pc=%08h",framebuffer_stores,framebuffer_loads,pixels,halt_pc);
        $finish;
    end
    initial begin #80ms; $fatal(1,"Compiled C display timeout"); end
endmodule
