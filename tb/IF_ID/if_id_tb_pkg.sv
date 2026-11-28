package if_id_tb_pkg;
    timeunit 1ns; 
    timeprecision 1ps;
    
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    `include "if_id_item.svh"
    `include "if_id_sequence.svh"
    `include "if_id_sequencer.svh"
    `include "if_id_driver.svh"
    `include "if_id_monitor.svh"
    `include "if_id_coverage.svh"
    `include "if_id_agent.svh"
    `include "if_id_scoreboard.svh"
    `include "if_id_env.svh"
    `include "if_id_test.svh"

endpackage : if_id_tb_pkg