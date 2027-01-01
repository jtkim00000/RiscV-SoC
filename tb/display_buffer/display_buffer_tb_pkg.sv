package display_buffer_tb_pkg;
    timeunit 1ns; 
    timeprecision 1ps;
    
    parameter int BUFFER_NX = 64;
    localparam int BUFFER_COL_WIDTH = (BUFFER_NX > 1) ? $clog2(BUFFER_NX) : 1;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    `include "display_buffer_item.svh"
    `include "display_buffer_sequence.svh"
    `include "display_buffer_sequencer.svh"
    `include "display_buffer_driver.svh"
    `include "display_buffer_monitor.svh"
    `include "display_buffer_coverage.svh"
    `include "display_buffer_agent.svh"
    `include "display_buffer_scoreboard.svh"
    `include "display_buffer_env.svh"
    `include "display_buffer_test.svh"

endpackage : display_buffer_tb_pkg