package id_ex_tb_pkg;
    timeunit 1ns; 
    timeprecision 1ps;
    
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    `include "id_ex_item.svh"
    `include "id_ex_sequence.svh"
    `include "id_ex_sequencer.svh"
    `include "id_ex_driver.svh"
    `include "id_ex_monitor.svh"
    `include "id_ex_coverage.svh"
    `include "id_ex_agent.svh"
    `include "id_ex_scoreboard.svh"
    `include "id_ex_env.svh"
    `include "id_ex_test.svh"

endpackage : id_ex_tb_pkg