// Simulation-only replacements for clock/PHY/HDMI IP. Never design sources.
`timescale 1ns/1ps
module IBUF(input wire I,output wire O);assign O=I;endmodule
module BUFG(input wire I,output wire O);assign O=I;endmodule
module clk_wiz_0(input logic clk_in1,reset,output bit clk_out1=0,
    output bit clk_out2=0,output bit cpu_clk=0,output logic locked);
    always #20 clk_out1=~clk_out1;
    always #4 clk_out2=~clk_out2;
    always #80 cpu_clk=~cpu_clk;
    initial begin locked=0;#200;locked=1;end
endmodule
module hdmi_tx_0(input logic pix_clk,pix_clkx5,pix_clk_locked,rst,
    input logic [7:0] red,green,blue,input logic hsync,vsync,vde,
    output wire TMDS_CLK_P,TMDS_CLK_N,output wire [2:0] TMDS_DATA_P,TMDS_DATA_N);
    assign TMDS_CLK_P=pix_clk;assign TMDS_CLK_N=~pix_clk;
    assign TMDS_DATA_P=vde ? {red[0],green[0],blue[0]} : '0;
    assign TMDS_DATA_N=~TMDS_DATA_P;
endmodule

module ddr3_subsystem_wrapper (
    output logic [0:0] axi_aresetn,
    input logic  clk_100mhz,
    input logic  ddr_sys_clk_p,
    input logic  ddr_sys_clk_n,
    output logic [12:0] ddr3_addr,
    output logic [2:0] ddr3_ba,
    output logic  ddr3_cas_n,
    output logic [0:0] ddr3_ck_n,
    output logic [0:0] ddr3_ck_p,
    output logic [0:0] ddr3_cke,
    output logic [1:0] ddr3_dm,
    inout wire [15:0] ddr3_dq,
    inout wire [1:0] ddr3_dqs_n,
    inout wire [1:0] ddr3_dqs_p,
    output logic [0:0] ddr3_odt,
    output logic  ddr3_ras_n,
    output logic  ddr3_reset_n,
    output logic  ddr3_we_n,
    output logic  init_calib_complete,
    output logic  req_ready,
    input logic  req_valid,
    input logic [63:0] req_wdata,
    input logic [23:0] req_word_addr,
    input logic  req_write,
    input logic [7:0] req_wstrb,
    output logic  rsp_error,
    output logic [63:0] rsp_rdata,
    input logic  rsp_ready,
    output logic  rsp_valid,
    input logic  sys_rst,
    output logic  ui_clk
);
    timeunit 1ns;timeprecision 1ps;
    byte unsigned memory[0:65535];
    bit pending=0, pause_responses=0;
    int startup=0, delay_cycles=0;
    int unsigned ticks=0;
    logic [63:0] saved_data;
    function automatic logic [31:0] color(int row,int col);
        return (row<<16)|(col<<8)|(row^col);
    endfunction
    initial begin
        ui_clk=0;rsp_valid=0;rsp_rdata=0;
        foreach(memory[i]) memory[i]=0;
        for(int row=0;row<48;row++) for(int col=0;col<64;col++) begin
            logic [31:0] cell_data;
            cell_data=color(row,col);
            for(int b=0;b<4;b++) memory[32'h4000+4*(row*64+col)+b]=cell_data[b*8+:8];
        end
    end
    // Behavioral memory only: model the new ~162.5 MHz UI clock.
    // Actual differential input buffering, PLL lock and PHY calibration are vendor IP.
    always #3.077ns ui_clk=~ui_clk;
    assign axi_aresetn=!sys_rst && startup>=8;
    assign init_calib_complete=axi_aresetn && startup>=16;
    assign req_ready=init_calib_complete && !pending && !rsp_valid && ticks[1:0]!=0;
    assign rsp_error=0;
    assign {ddr3_addr,ddr3_ba,ddr3_cas_n,ddr3_ck_n,ddr3_ck_p,ddr3_cke,ddr3_dm,
        ddr3_odt,ddr3_ras_n,ddr3_reset_n,ddr3_we_n}='0;
    assign ddr3_dq='z;assign ddr3_dqs_n='z;assign ddr3_dqs_p='z;
    always @(posedge ui_clk) begin
        ticks<=ticks+1;
        if(sys_rst) begin
            startup<=0;pending<=0;rsp_valid<=0;rsp_rdata<=0;
        end else begin
            if(startup<16) startup<=startup+1;
            if(rsp_valid && rsp_ready) rsp_valid<=0;
            if(pending && !pause_responses) begin
                if(delay_cycles==0) begin
                    rsp_rdata<=saved_data;rsp_valid<=1;pending<=0;
                end else delay_cycles<=delay_cycles-1;
            end
            if(req_valid && req_ready) begin
                if(req_word_addr>=8192) $fatal(1,"Test DDR address outside modeled memory");
                for(int b=0;b<8;b++) begin
                    if(req_write && req_wstrb[b]) memory[int'(req_word_addr)*8+b]=req_wdata[b*8+:8];
                    saved_data[b*8+:8]=memory[int'(req_word_addr)*8+b];
                end
                pending<=1;delay_cycles<=2+int'(ticks[2:0]);
            end
        end
    end
endmodule
