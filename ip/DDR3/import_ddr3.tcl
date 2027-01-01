# Source from an open RiscV-SoC Vivado project, or open the project first.
# Recreates the example's complete subsystem without its example application.
if {[llength [get_projects -quiet]] != 1} {
    error {Open the RiscV-SoC Vivado project before sourcing import_ddr3.tcl}
}
set ddr_repo_root [file normalize [file join [file dirname [info script]] ../..]]
set ddr_original_top [get_property top [get_filesets sources_1]]
# Vivado module references cannot resolve under DisplayOnly/manual order.
set_property source_mgmt_mode All [current_project]
if {[get_property PART [current_project]] ne {xc7s50csga324-1}} {
    error {This DDR3 subsystem requires xc7s50csga324-1}
}
foreach ddr_source {ddr3_simple_axi.v ddr3_subsystem_wrapper.v} {
    set ddr_path [file join $ddr_repo_root rtl DDR3 $ddr_source]
    if {![llength [get_files -quiet $ddr_path]]} {
        add_files -norecurse -fileset sources_1 $ddr_path
    }
}
update_compile_order -fileset sources_1
if {[llength [get_files -quiet */ddr3_subsystem.bd]]} {
    open_bd_design [get_files */ddr3_subsystem.bd]
}
if {![llength [get_files -quiet */ddr3_subsystem.bd]] || ![llength [get_bd_cells -quiet]]} {
    set ddr_create_result [source [file join $ddr_repo_root ip DDR3 ddr3_subsystem.tcl]]
    if {[llength [get_bd_cells -quiet]] != 7} {
        error "DDR3 subsystem creation did not complete: $ddr_create_result"
    }
}
set ddr_bd [get_files */ddr3_subsystem.bd]
open_bd_design $ddr_bd
validate_bd_design
foreach ddr_cell {mig_7series_0 clk_wiz_0 proc_sys_reset_0 xlconstant_0 simple_access ref_clock_unlocked mig_reset_or} {
    if {![llength [get_bd_cells -quiet $ddr_cell]]} {error "Missing DDR3 cell: $ddr_cell"}
}
save_bd_design
generate_target all $ddr_bd
set_property top $ddr_original_top [get_filesets sources_1]
update_compile_order -fileset sources_1
puts "DDR3_IMPORT_OK: subsystem generated; project top remains $ddr_original_top"
