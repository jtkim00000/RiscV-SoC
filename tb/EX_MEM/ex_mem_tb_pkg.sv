package ex_mem_tb_pkg;
    timeunit 1ns; 
    timeprecision 1ps;
    
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    `include "ex_mem_item.svh"
    `include "ex_mem_sequence.svh"
    `include "ex_mem_sequencer.svh"
    `include "ex_mem_driver.svh"
    `include "ex_mem_monitor.svh"
    `include "ex_mem_coverage.svh"
    `include "ex_mem_agent.svh"
    `include "ex_mem_scoreboard.svh"
    `include "ex_mem_env.svh"
    `include "ex_mem_test.svh"

endpackage : ex_mem_tb_pkg