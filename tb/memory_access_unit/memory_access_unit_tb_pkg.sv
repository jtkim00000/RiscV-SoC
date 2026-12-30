package memory_access_unit_tb_pkg;
    timeunit 1ns; 
    timeprecision 1ps;
    
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    `include "memory_access_unit_item.svh"
    `include "memory_access_unit_sequence.svh"
    `include "memory_access_unit_sequencer.svh"
    `include "memory_access_unit_driver.svh"
    `include "memory_access_unit_monitor.svh"
    `include "memory_access_unit_coverage.svh"
    `include "memory_access_unit_agent.svh"
    `include "memory_access_unit_scoreboard.svh"
    `include "memory_access_unit_env.svh"
    `include "memory_access_unit_test.svh"

endpackage : memory_access_unit_tb_pkg