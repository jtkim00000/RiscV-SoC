# Source in the open sv-cpu project. Configures RTL ILA only; launches no runs.
if {[llength [get_projects -quiet]] != 1} {error "Open the RISC-V project first"}
set calibration_repo [file normalize [file join [file dirname [info script]] ../..]]
set calibration_bd [get_files -quiet */ddr3_subsystem.bd]
if {[llength $calibration_bd] != 1} {error "Expected exactly one DDR3 block design"}
# Vivado BASIC allows RTL ILA instantiation (up to five probes), but not
# create_debug_core insertion. Global BD synthesis resolves downward RTL
# references to the MIG internals. Generated vendor RTL is never patched.
set_property SYNTH_CHECKPOINT_MODE None $calibration_bd
set calibration_source [file join $calibration_repo rtl DDR3 ddr3_calibration_monitor.sv]
if {![llength [get_files -quiet $calibration_source]]} {
    add_files -norecurse -fileset sources_1 $calibration_source
}
set_property FILE_TYPE SystemVerilog [get_files $calibration_source]
if {![llength [get_ips -quiet ddr_calibration_ila]]} {
    create_ip -name ila -vendor xilinx.com -library ip -version 6.2 -module_name ddr_calibration_ila
}
set_property -dict [list \
    CONFIG.C_NUM_OF_PROBES {5} \
    CONFIG.C_PROBE0_WIDTH {16} \
    CONFIG.C_PROBE1_WIDTH {32} \
    CONFIG.C_PROBE2_WIDTH {7} \
    CONFIG.C_PROBE3_WIDTH {16} \
    CONFIG.C_PROBE4_WIDTH {1} \
    CONFIG.C_DATA_DEPTH {1024} \
    CONFIG.C_INPUT_PIPE_STAGES {1} \
    CONFIG.C_ADV_TRIGGER {false}] [get_ips ddr_calibration_ila]
generate_target all [get_ips ddr_calibration_ila]
set calibration_xdc [file join $calibration_repo ip DDR3 ddr_calibration_debug.xdc]
if {![llength [get_files -quiet $calibration_xdc]]} {
    add_files -norecurse -fileset constrs_1 $calibration_xdc
}
set_property USED_IN_SYNTHESIS false [get_files $calibration_xdc]
set_property USED_IN_IMPLEMENTATION true [get_files $calibration_xdc]
set_property PROCESSING_ORDER LATE [get_files $calibration_xdc]
set calibration_post [file join $calibration_repo ip DDR3 write_calibration_probes.tcl]
set calibration_previous_post [get_property STEPS.WRITE_BITSTREAM.TCL.POST [get_runs impl_1]]
set calibration_chain [file join [get_property DIRECTORY [current_project]] .ddr_calibration_post.tcl]
if {$calibration_previous_post eq $calibration_chain} {
    set calibration_post $calibration_chain
} elseif {$calibration_previous_post ne "" && $calibration_previous_post ne $calibration_post} {
    # Preserve an existing user's post-bitstream hook.
    set calibration_chain [file join [get_property DIRECTORY [current_project]] .ddr_calibration_post.tcl]
    set calibration_handle [open $calibration_chain w]
    puts $calibration_handle [list source $calibration_previous_post]
    puts $calibration_handle [list source $calibration_post]
    close $calibration_handle
    set calibration_post $calibration_chain
}
set_property STEPS.WRITE_BITSTREAM.TCL.POST $calibration_post [get_runs impl_1]
update_compile_order -fileset sources_1
puts "DDR_CALIBRATION_ILA_CONFIGURED: one RTL ILA, five probes, 100 MHz debug clock; no builds launched"
