package stall_tb_pkg;
    timeunit 1ns; 
    timeprecision 1ps;
    
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    `include "stall_item.svh"
    `include "stall_sequence.svh"
    `include "stall_sequencer.svh"
    `include "stall_driver.svh"
    `include "stall_monitor.svh"
    `include "stall_coverage.svh"
    `include "stall_agent.svh"
    `include "stall_scoreboard.svh"
    `include "stall_env.svh"
    `include "stall_test.svh"

endpackage : stall_tb_pkg