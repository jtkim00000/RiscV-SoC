`timescale 1ns/1ps
module pixel_timing_case #(parameter int NX=64, NY=48)(output bit done);
    localparam int CW=(NX>1)?$clog2(NX):1;
    localparam int RW=(NY>1)?$clog2(NY):1;
    localparam int SCALE=((640/NX)<(480/NY))?(640/NX):(480/NY);
    localparam int XO=(640-NX*SCALE)/2, YO=(480-NY*SCALE)/2;
    bit clk=0, reset=1;
    always #5 clk=~clk;
    logic hs,vs,active,cell_enable,prepare,finished;
    logic [9:0] x,y,px,py;
    logic [CW-1:0] column;
    logic [RW-1:0] row;
    logic mapper_valid;
    logic [((NX*NY>1)?$clog2(NX*NY):1)-1:0] address;
    int preparations=0, releases=0, reads=0, checks=0;
    bit expected_read,expected_prepare,expected_done;
    bit previous_read=0;
    int next_y;
    display_bank_controller_if #(.NX(NX),.NY(NY)) bank_if(clk);
    display_bank_controller #(.NX(NX),.NY(NY)) controller(bank_if.DUT);
    assign bank_if.reset_n=!reset;
    assign bank_if.free_ready=1;
    assign bank_if.cell_read_enable=cell_enable;
    assign bank_if.cell_column=column;
    assign bank_if.row_prepare=prepare;
    assign bank_if.prepare_row=row;
    assign bank_if.row_done=finished;
    // A simple completed-row source; each descriptor is held until accepted.
    always_ff @(posedge clk) begin
        if(reset) begin
            bank_if.row_valid<=1;
            bank_if.row_number<='0;
            bank_if.row_bank<=0;
        end else if(bank_if.row_valid && bank_if.row_ready) begin
            bank_if.row_number<=(bank_if.row_number==NY-1)?'0:bank_if.row_number+1'b1;
            bank_if.row_bank<=!bank_if.row_bank;
        end
    end
    vga_sync sync(.clk(clk),.reset(reset),.hsync(hs),.vsync(vs),
        .video_active(active),.px(px),.py(py),.scan_x(x),.scan_y(y));
    pixel_mapper #(.NX(NX),.NY(NY)) mapper(.x_pix(px),.y_pix(py),
        .cell_valid(mapper_valid),.cell_address(address));
    display_pixel_timing #(.NX(NX),.NY(NY)) timing(.reset(reset),
        .scan_x(x),.scan_y(y),.cell_read_enable(cell_enable),.cell_column(column),
        .row_prepare(prepare),.prepare_row(row),.row_done(finished));
    initial begin
        repeat(3) @(negedge clk);
        if(cell_enable || prepare || finished) $fatal(1,"Events during reset");
        reset=0;
        // Run one startup frame, then check one entire steady-state frame.
        repeat(800*525) @(negedge clk);
        for(int i=0;i<800*525;i++) begin
            @(posedge clk);
            next_y=(y==524)?0:int'(y)+1;
            expected_read=(x>=XO && x<XO+NX*SCALE && y>=YO && y<YO+NY*SCALE);
            expected_prepare=0;
            expected_done=0;
            // Independent row-boundary enumeration rather than the DUT modulo tests.
            for(int r=0;r<NY;r++) begin
                if(x==798 && next_y==YO+r*SCALE) begin
                    expected_prepare=1;
                    if(row!==RW'(r)) $fatal(1,"Wrong prepare row");
                end
                if(x==640 && y==YO+(r+1)*SCALE-1) expected_done=1;
            end
            if(cell_enable!==expected_read || prepare!==expected_prepare || finished!==expected_done)
                $fatal(1,"Timing mismatch NX=%0d NY=%0d x=%0d y=%0d",NX,NY,x,y);
            if(cell_enable !== (active && mapper_valid)) $fatal(1,"Mapper region mismatch");
            if(cell_enable && column!==CW'(address%NX)) $fatal(1,"Column mismatch");
            if(bank_if.underflow) $fatal(1,"Controller underflow with rows available");
            if(bank_if.read_enable!==cell_enable) $fatal(1,"First/last pixel lost");
            if(bank_if.pixel_data_valid!==previous_read) $fatal(1,"Pixel latency mismatch");
            previous_read=cell_enable;
            preparations+=int'(prepare); releases+=int'(finished); reads+=int'(cell_enable); checks++;
            @(negedge clk);
        end
        if(preparations!=NY || releases!=NY || reads!=NX*NY*SCALE*SCALE)
            $fatal(1,"Wrong frame event totals");
        $display("PASS: grid %0dx%0d, scale %0d, checks %0d, prepares %0d, releases %0d, pixels %0d",NX,NY,SCALE,checks,preparations,releases,reads);
        done=1;
    end
endmodule
module display_pixel_timing_tb;
    wire [2:0] done;
    pixel_timing_case #(.NX(64),.NY(48)) full_grid(done[0]);
    pixel_timing_case #(.NX(8),.NY(4)) centered_grid(done[1]);
    pixel_timing_case #(.NX(640),.NY(480)) full_resolution(done[2]);
    initial begin
        wait(&done);
        $display("PASS: display pixel timing and bank controller integration");
        $finish;
    end
    initial begin #10000000; $fatal(1,"Timeout"); end
endmodule
