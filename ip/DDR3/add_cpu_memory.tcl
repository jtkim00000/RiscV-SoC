# Source from the RISC-V Vivado project after importing the DDR3 subsystem.
set memory_repo [file normalize [file join [file dirname [info script]] ../..]]
foreach memory_rel {
    interfaces/DDR3/memory_access_unit_if.sv
    interfaces/DDR3/ddr3_clock_domain_if.sv
    rtl/DDR3/memory_access_unit.sv
    rtl/DDR3/ddr3_clock_domain.sv
    rtl/DDR3/ddr3_subsystem_wrapper.v
} {
    set memory_file [file join $memory_repo $memory_rel]
    if {![llength [get_files -quiet -of_objects [get_filesets sources_1] $memory_file]]} {
        add_files -norecurse -fileset sources_1 $memory_file
    }
}
source [file join $memory_repo ip DDR3 add_clock_domain.tcl]
update_compile_order -fileset sources_1

# Existing CPU program benches now use a delayed DDR wrapper responder.
set memory_model [file join $memory_repo tb programs cpu_ddr_test_memory.sv]
foreach memory_set [get_filesets -filter {FILESET_TYPE == "SimulationSrcs"}] {
    if {[llength [get_files -quiet -of_objects $memory_set */programs/*.sv]] &&
        ![llength [get_files -quiet -of_objects $memory_set $memory_model]]} {
        add_files -norecurse -fileset $memory_set $memory_model
        update_compile_order -fileset $memory_set
    }
}

# top.sv supplies one shared buffered 100 MHz clock to both clock IPs.
set cpu_clock_ip [get_ips -quiet clk_wiz_0]
if {[llength $cpu_clock_ip] && [get_property CONFIG.PRIM_SOURCE $cpu_clock_ip] ne {No_buffer}} {
    set_property CONFIG.PRIM_SOURCE No_buffer $cpu_clock_ip
    generate_target all $cpu_clock_ip
}
if {[llength [get_files -quiet */ddr3_subsystem.bd]]} {
    open_bd_design [get_files */ddr3_subsystem.bd]
    if {[get_property CONFIG.PRIM_SOURCE [get_bd_cells clk_wiz_0]] ne {No_buffer}} {
        set_property CONFIG.PRIM_SOURCE No_buffer [get_bd_cells clk_wiz_0]
        save_bd_design
        generate_target all [get_files */ddr3_subsystem.bd]
    }
}
update_compile_order -fileset sources_1
