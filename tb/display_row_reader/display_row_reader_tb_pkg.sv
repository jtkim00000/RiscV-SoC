package display_row_reader_tb_pkg;
    timeunit 1ns; 
    timeprecision 1ps;
    
    localparam int READER_NX=64, READER_NY=48;
    localparam int COL_WIDTH=$clog2(READER_NX), ROW_WIDTH=$clog2(READER_NY);
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    `include "display_row_reader_item.svh"
    `include "display_row_reader_sequence.svh"
    `include "display_row_reader_sequencer.svh"
    `include "display_row_reader_driver.svh"
    `include "display_row_reader_monitor.svh"
    `include "display_row_reader_coverage.svh"
    `include "display_row_reader_agent.svh"
    `include "display_row_reader_scoreboard.svh"
    `include "display_row_reader_env.svh"
    `include "display_row_reader_test.svh"

endpackage : display_row_reader_tb_pkg