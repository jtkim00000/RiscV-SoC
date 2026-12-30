// Simulation-only responder for the CPU program tests; no DDR3 PHY model.
module cpu_ddr_test_memory (
    input logic reset,
    output bit ui_clk = 0,
    output wire ddr_reset_n,
    output wire init_calib_complete,
    input logic req_valid,
    output wire req_ready,
    input logic req_write,
    input logic [23:0] req_word_addr,
    input logic [63:0] req_wdata,
    input logic [7:0] req_wstrb,
    output logic rsp_valid = 0,
    input logic rsp_ready,
    output logic [63:0] rsp_rdata = 0,
    output wire rsp_error
);
    timeunit 1ns; timeprecision 1ps;
    byte unsigned memory [0:2047];
    bit pending = 0;
    int delay_cycles = 0;
    logic [63:0] readback;
    always #3ns ui_clk = ~ui_clk;
    assign ddr_reset_n = !reset;
    assign init_calib_complete = !reset;
    assign req_ready = !reset && !pending && !rsp_valid;
    assign rsp_error = 1'b0;
    always @(posedge ui_clk) begin
        if(reset) begin
            pending=0;
            rsp_valid<=0;
            rsp_rdata<=0;
            foreach(memory[i]) memory[i]=0;
        end else begin
            if(rsp_valid && rsp_ready) rsp_valid<=0;
            if(pending) begin
                if(delay_cycles==0) begin
                    rsp_rdata<=readback;
                    rsp_valid<=1;
                    pending=0;
                end else delay_cycles--;
            end
            if(req_valid && req_ready) begin
                if(req_word_addr>=256) $fatal(1,"Program test memory address out of range");
                for(int i=0;i<8;i++) begin
                    if(req_write && req_wstrb[i]) memory[int'(req_word_addr)*8+i]=req_wdata[i*8+:8];
                    readback[i*8+:8]=memory[int'(req_word_addr)*8+i];
                end
                pending=1;
                delay_cycles=3;
            end
        end
    end
endmodule : cpu_ddr_test_memory
