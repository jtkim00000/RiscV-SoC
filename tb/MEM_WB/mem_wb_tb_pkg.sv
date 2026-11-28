package mem_wb_tb_pkg;
    timeunit 1ns; 
    timeprecision 1ps;
    
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    `include "mem_wb_item.svh"
    `include "mem_wb_sequence.svh"
    `include "mem_wb_sequencer.svh"
    `include "mem_wb_driver.svh"
    `include "mem_wb_monitor.svh"
    `include "mem_wb_coverage.svh"
    `include "mem_wb_agent.svh"
    `include "mem_wb_scoreboard.svh"
    `include "mem_wb_env.svh"
    `include "mem_wb_test.svh"

endpackage : mem_wb_tb_pkg