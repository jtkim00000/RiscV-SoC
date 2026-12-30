# Source from an open Vivado project to add the bridge and its CDC constraints.
set cdc_repo [file normalize [file join [file dirname [info script]] ../..]]
set cdc_rtl [file join $cdc_repo rtl DDR3 ddr3_clock_domain.sv]
set cdc_xdc [file join $cdc_repo ip DDR3 ddr3_clock_domain_constraints.tcl]
if {![llength [get_files -quiet $cdc_rtl]]} {
    add_files -norecurse -fileset sources_1 $cdc_rtl
}
if {![llength [get_files -quiet $cdc_xdc]]} {
    add_files -norecurse -fileset constrs_1 $cdc_xdc
}
set_property PROCESSING_ORDER LATE [get_files $cdc_xdc]
set_property USED_IN_SIMULATION false [get_files $cdc_xdc]
update_compile_order -fileset sources_1
