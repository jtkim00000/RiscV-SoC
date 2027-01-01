package display_bank_controller_tb_pkg;
    timeunit 1ns; 
    timeprecision 1ps;
    
    localparam int BANK_NX=64, BANK_NY=48;
    localparam int COL_WIDTH=$clog2(BANK_NX), ROW_WIDTH=$clog2(BANK_NY);
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    `include "display_bank_controller_item.svh"
    `include "display_bank_controller_sequence.svh"
    `include "display_bank_controller_sequencer.svh"
    `include "display_bank_controller_driver.svh"
    `include "display_bank_controller_monitor.svh"
    `include "display_bank_controller_coverage.svh"
    `include "display_bank_controller_agent.svh"
    `include "display_bank_controller_scoreboard.svh"
    `include "display_bank_controller_env.svh"
    `include "display_bank_controller_test.svh"

endpackage : display_bank_controller_tb_pkg