package async_fifo_tb_pkg;
    timeunit 1ns; 
    timeprecision 1ps;
    
    `ifndef FIFO_DATA_WIDTH
        `define FIFO_DATA_WIDTH 7
    `endif
    parameter int DATA_WIDTH = `FIFO_DATA_WIDTH;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    `include "async_fifo_item.svh"
    `include "async_fifo_sequence.svh"
    `include "async_fifo_sequencer.svh"
    `include "async_fifo_driver.svh"
    `include "async_fifo_monitor.svh"
    `include "async_fifo_coverage.svh"
    `include "async_fifo_agent.svh"
    `include "async_fifo_scoreboard.svh"
    `include "async_fifo_env.svh"
    `include "async_fifo_test.svh"

endpackage : async_fifo_tb_pkg