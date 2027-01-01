//Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
//Copyright 2022-2026 Advanced Micro Devices, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2026.1 (win64) Build 6511674 Tue Jun 16 11:02:23 MDT 2026
//Date        : Thu Dec 31 16:54:31 2026
//Host        : Jesse-Loq running 64-bit major release  (build 9200)
//Command     : generate_target ddr3_subsystem_wrapper.bd
//Design      : ddr3_subsystem_wrapper
//Purpose     : IP block netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

module ddr3_subsystem_wrapper
   (axi_aresetn,
    clk_100mhz,
    ddr3_addr,
    ddr3_ba,
    ddr3_cas_n,
    ddr3_ck_n,
    ddr3_ck_p,
    ddr3_cke,
    ddr3_dm,
    ddr3_dq,
    ddr3_dqs_n,
    ddr3_dqs_p,
    ddr3_odt,
    ddr3_ras_n,
    ddr3_reset_n,
    ddr3_we_n,
    ddr_sys_clk_n,
    ddr_sys_clk_p,
    init_calib_complete,
    req_ready,
    req_valid,
    req_wdata,
    req_word_addr,
    req_write,
    req_wstrb,
    rsp_error,
    rsp_rdata,
    rsp_ready,
    rsp_valid,
    sys_rst,
    ui_clk);
  output [0:0]axi_aresetn;
  input clk_100mhz;
  output [12:0]ddr3_addr;
  output [2:0]ddr3_ba;
  output ddr3_cas_n;
  output [0:0]ddr3_ck_n;
  output [0:0]ddr3_ck_p;
  output [0:0]ddr3_cke;
  output [1:0]ddr3_dm;
  inout [15:0]ddr3_dq;
  inout [1:0]ddr3_dqs_n;
  inout [1:0]ddr3_dqs_p;
  output [0:0]ddr3_odt;
  output ddr3_ras_n;
  output ddr3_reset_n;
  output ddr3_we_n;
  input ddr_sys_clk_n;
  input ddr_sys_clk_p;
  output init_calib_complete;
  output req_ready;
  input req_valid;
  input [63:0]req_wdata;
  input [23:0]req_word_addr;
  input req_write;
  input [7:0]req_wstrb;
  output rsp_error;
  output [63:0]rsp_rdata;
  input rsp_ready;
  output rsp_valid;
  input sys_rst;
  output ui_clk;

  wire [0:0]axi_aresetn;
  wire clk_100mhz;
  wire [12:0]ddr3_addr;
  wire [2:0]ddr3_ba;
  wire ddr3_cas_n;
  wire [0:0]ddr3_ck_n;
  wire [0:0]ddr3_ck_p;
  wire [0:0]ddr3_cke;
  wire [1:0]ddr3_dm;
  wire [15:0]ddr3_dq;
  wire [1:0]ddr3_dqs_n;
  wire [1:0]ddr3_dqs_p;
  wire [0:0]ddr3_odt;
  wire ddr3_ras_n;
  wire ddr3_reset_n;
  wire ddr3_we_n;
  wire ddr_sys_clk_n;
  wire ddr_sys_clk_p;
  wire init_calib_complete;
  wire req_ready;
  wire req_valid;
  wire [63:0]req_wdata;
  wire [23:0]req_word_addr;
  wire req_write;
  wire [7:0]req_wstrb;
  wire rsp_error;
  wire [63:0]rsp_rdata;
  wire rsp_ready;
  wire rsp_valid;
  wire sys_rst;
  wire ui_clk;

  ddr3_subsystem ddr3_subsystem_i
       (.axi_aresetn(axi_aresetn),
        .clk_100mhz(clk_100mhz),
        .ddr3_addr(ddr3_addr),
        .ddr3_ba(ddr3_ba),
        .ddr3_cas_n(ddr3_cas_n),
        .ddr3_ck_n(ddr3_ck_n),
        .ddr3_ck_p(ddr3_ck_p),
        .ddr3_cke(ddr3_cke),
        .ddr3_dm(ddr3_dm),
        .ddr3_dq(ddr3_dq),
        .ddr3_dqs_n(ddr3_dqs_n),
        .ddr3_dqs_p(ddr3_dqs_p),
        .ddr3_odt(ddr3_odt),
        .ddr3_ras_n(ddr3_ras_n),
        .ddr3_reset_n(ddr3_reset_n),
        .ddr3_we_n(ddr3_we_n),
        .ddr_sys_clk_n(ddr_sys_clk_n),
        .ddr_sys_clk_p(ddr_sys_clk_p),
        .init_calib_complete(init_calib_complete),
        .req_ready(req_ready),
        .req_valid(req_valid),
        .req_wdata(req_wdata),
        .req_word_addr(req_word_addr),
        .req_write(req_write),
        .req_wstrb(req_wstrb),
        .rsp_error(rsp_error),
        .rsp_rdata(rsp_rdata),
        .rsp_ready(rsp_ready),
        .rsp_valid(rsp_valid),
        .sys_rst(sys_rst),
        .ui_clk(ui_clk));
endmodule
