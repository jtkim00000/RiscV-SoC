module async_fifo_tb_top;
    timeunit 1ns; timeprecision 1ps;
    import uvm_pkg::*;
    import async_fifo_tb_pkg::*;
    `ifndef FIFO_ADDR_WIDTH
        `define FIFO_ADDR_WIDTH 1
    `endif
    parameter int ADDR_WIDTH=`FIFO_ADDR_WIDTH;
    bit write_clk=0,read_clk=0;
    int write_half=5,read_half=7;
    async_fifo_if #(DATA_WIDTH) fifo_if(write_clk,read_clk);
    async_fifo #(.DATA_WIDTH(DATA_WIDTH),.ADDR_WIDTH(ADDR_WIDTH)) dut(fifo_if.DUT);
    initial begin
        void'($value$plusargs("WRITE_HALF=%d",write_half));
        void'($value$plusargs("READ_HALF=%d",read_half));
        if(write_half<1 || read_half<1) $fatal(1,"Clock periods must be positive");
        $display("FIFO clocks: write half=%0d ns, read half=%0d ns",write_half,read_half);
        fork
            forever #(write_half*1ns) write_clk=~write_clk;
            forever #(read_half*1ns) read_clk=~read_clk;
        join
    end
    initial begin
        fifo_if.write_reset_n=0;fifo_if.read_reset_n=0;
        fifo_if.write_valid=0;fifo_if.write_data='0;fifo_if.read_ready=0;
        uvm_config_db#(virtual async_fifo_if #(DATA_WIDTH).TEST)::set(null,"uvm_test_top.m_top_env.m_agent.m_driver","vif",fifo_if);
        uvm_config_db#(virtual async_fifo_if #(DATA_WIDTH).MONITOR)::set(null,"uvm_test_top.m_top_env.m_agent.m_monitor","vif",fifo_if);
        uvm_config_db#(int unsigned)::set(null,"uvm_test_top.m_top_env.*","depth",1<<ADDR_WIDTH);
        run_test("async_fifo_test");
    end
    initial begin #5ms;$fatal(1,"FIFO test timeout");end
endmodule

