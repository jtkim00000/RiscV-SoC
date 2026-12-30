// One outstanding, aligned 64-bit transaction at a time.
// All request/response signals are synchronous to MIG ui_clk.
// A word address selects eight bytes; 24 address bits cover 128 MiB.
module ddr3_simple_axi (
    (* X_INTERFACE_INFO = "xilinx.com:signal:clock:1.0 ui_clk CLK", X_INTERFACE_PARAMETER = "ASSOCIATED_BUSIF M_AXI, ASSOCIATED_RESET axi_aresetn" *)
    input wire ui_clk,
    (* X_INTERFACE_INFO = "xilinx.com:signal:reset:1.0 axi_aresetn RST", X_INTERFACE_PARAMETER = "POLARITY ACTIVE_LOW" *)
    input wire axi_aresetn,
    input wire init_calib_complete,
    input wire req_valid,
    output wire req_ready,
    input wire req_write,
    input wire [23:0] req_word_addr,
    input wire [63:0] req_wdata,
    input wire [7:0] req_wstrb, // One enables the corresponding write-data byte.
    output reg rsp_valid,
    input wire rsp_ready,
    output reg [63:0] rsp_rdata,
    output reg rsp_error,

    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI AWID" *)
    output wire [3:0] m_axi_awid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI AWADDR", X_INTERFACE_PARAMETER = "PROTOCOL AXI4, DATA_WIDTH 64, ADDR_WIDTH 27, ID_WIDTH 4, HAS_BURST 1, HAS_LOCK 1, HAS_CACHE 1, HAS_PROT 1, HAS_QOS 1, SUPPORTS_NARROW_BURST 0, NUM_READ_OUTSTANDING 1, NUM_WRITE_OUTSTANDING 1, MAX_BURST_LENGTH 1" *)
    output wire [26:0] m_axi_awaddr,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI AWLEN" *)
    output wire [7:0] m_axi_awlen,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI AWSIZE" *)
    output wire [2:0] m_axi_awsize,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI AWBURST" *)
    output wire [1:0] m_axi_awburst,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI AWLOCK" *)
    output wire m_axi_awlock,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI AWCACHE" *)
    output wire [3:0] m_axi_awcache,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI AWPROT" *)
    output wire [2:0] m_axi_awprot,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI AWQOS" *)
    output wire [3:0] m_axi_awqos,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI AWVALID" *)
    output wire m_axi_awvalid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI AWREADY" *)
    input wire m_axi_awready,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI WDATA" *)
    output wire [63:0] m_axi_wdata,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI WSTRB" *)
    output wire [7:0] m_axi_wstrb,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI WLAST" *)
    output wire m_axi_wlast,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI WVALID" *)
    output wire m_axi_wvalid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI WREADY" *)
    input wire m_axi_wready,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI BID" *)
    input wire [3:0] m_axi_bid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI BRESP" *)
    input wire [1:0] m_axi_bresp,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI BVALID" *)
    input wire m_axi_bvalid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI BREADY" *)
    output wire m_axi_bready,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI ARID" *)
    output wire [3:0] m_axi_arid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI ARADDR" *)
    output wire [26:0] m_axi_araddr,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI ARLEN" *)
    output wire [7:0] m_axi_arlen,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI ARSIZE" *)
    output wire [2:0] m_axi_arsize,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI ARBURST" *)
    output wire [1:0] m_axi_arburst,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI ARLOCK" *)
    output wire m_axi_arlock,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI ARCACHE" *)
    output wire [3:0] m_axi_arcache,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI ARPROT" *)
    output wire [2:0] m_axi_arprot,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI ARQOS" *)
    output wire [3:0] m_axi_arqos,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI ARVALID" *)
    output wire m_axi_arvalid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI ARREADY" *)
    input wire m_axi_arready,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI RID" *)
    input wire [3:0] m_axi_rid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI RDATA" *)
    input wire [63:0] m_axi_rdata,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI RRESP" *)
    input wire [1:0] m_axi_rresp,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI RLAST" *)
    input wire m_axi_rlast,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI RVALID" *)
    input wire m_axi_rvalid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI RREADY" *)
    output wire m_axi_rready
);
    localparam IDLE=3'd0, WRITE_SEND=3'd1, WRITE_RESPONSE=3'd2,
               READ_ADDRESS=3'd3, READ_DATA=3'd4, RESPONSE=3'd5;
    reg [2:0] state;
    reg [26:0] address;
    reg [63:0] write_data;
    reg [7:0] write_strobe;
    reg aw_sent, w_sent;

    assign req_ready = axi_aresetn && init_calib_complete && (state == IDLE);
    assign m_axi_awid = 0;
    assign m_axi_arid = 0;
    assign m_axi_awaddr = address;
    assign m_axi_araddr = address;
    assign m_axi_awlen = 0;
    assign m_axi_arlen = 0;
    assign m_axi_awsize = 3'd3;
    assign m_axi_arsize = 3'd3;
    assign m_axi_awburst = 2'b01;
    assign m_axi_arburst = 2'b01;
    assign m_axi_awlock = 0;
    assign m_axi_arlock = 0;
    assign m_axi_awcache = 0;
    assign m_axi_arcache = 0;
    assign m_axi_awprot = 0;
    assign m_axi_arprot = 0;
    assign m_axi_awqos = 0;
    assign m_axi_arqos = 0;
    assign m_axi_wdata = write_data;
    assign m_axi_wstrb = write_strobe;
    assign m_axi_wlast = 1;
    assign m_axi_awvalid = axi_aresetn && (state == WRITE_SEND) && !aw_sent;
    assign m_axi_wvalid = axi_aresetn && (state == WRITE_SEND) && !w_sent;
    assign m_axi_bready = axi_aresetn && (state == WRITE_RESPONSE);
    assign m_axi_arvalid = axi_aresetn && (state == READ_ADDRESS);
    assign m_axi_rready = axi_aresetn && (state == READ_DATA);

    always @(posedge ui_clk) begin
        if (!axi_aresetn) begin
            state <= IDLE;
            address <= 0;
            write_data <= 0;
            write_strobe <= 0;
            aw_sent <= 0;
            w_sent <= 0;
            rsp_valid <= 0;
            rsp_rdata <= 0;
            rsp_error <= 0;
        end else begin
            case (state)
                IDLE: if (req_valid && req_ready) begin
                    address <= {req_word_addr, 3'b000};
                    write_data <= req_wdata;
                    write_strobe <= req_wstrb;
                    aw_sent <= 0;
                    w_sent <= 0;
                    rsp_error <= 0;
                    state <= req_write ? WRITE_SEND : READ_ADDRESS;
                end
                WRITE_SEND: begin
                    if (m_axi_awvalid && m_axi_awready) aw_sent <= 1;
                    if (m_axi_wvalid && m_axi_wready) w_sent <= 1;
                    if ((aw_sent || m_axi_awready) && (w_sent || m_axi_wready))
                        state <= WRITE_RESPONSE;
                end
                WRITE_RESPONSE: if (m_axi_bvalid && m_axi_bready) begin
                    rsp_rdata <= 0;
                    rsp_error <= (m_axi_bresp != 2'b00) || (m_axi_bid != 0);
                    rsp_valid <= 1;
                    state <= RESPONSE;
                end
                READ_ADDRESS: if (m_axi_arvalid && m_axi_arready)
                    state <= READ_DATA;
                READ_DATA: if (m_axi_rvalid && m_axi_rready) begin
                    rsp_rdata <= m_axi_rdata;
                    rsp_error <= (m_axi_rresp != 2'b00) || (m_axi_rid != 0) || !m_axi_rlast;
                    rsp_valid <= 1;
                    state <= RESPONSE;
                end
                RESPONSE: if (rsp_valid && rsp_ready) begin
                    rsp_valid <= 0;
                    state <= IDLE;
                end
                default: begin
                    state <= IDLE;
                    rsp_valid <= 0;
                end
            endcase
        end
    end
endmodule
