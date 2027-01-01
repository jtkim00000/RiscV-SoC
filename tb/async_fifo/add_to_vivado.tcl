# Source from the RISC-V project to add the reusable FIFO and its UVM bench.
set fifo_repo [file normalize [file join [file dirname [info script]] ../..]]
set fifo_tb [file join $fifo_repo tb async_fifo]
foreach rel {interfaces/general/async_fifo_if.sv rtl/general/async_fifo.sv} {
    set f [file join $fifo_repo $rel]
    if {![llength [get_files -quiet -of_objects [get_filesets sources_1] $f]]} {
        add_files -norecurse -fileset sources_1 $f
    }
}
if {![llength [get_filesets -quiet async_fifo]]} {create_fileset -simset async_fifo}
set fifo_files [concat [list [file join $fifo_repo interfaces general async_fifo_if.sv] \
    [file join $fifo_repo rtl general async_fifo.sv]] [glob -directory $fifo_tb *.sv *.svh]]
foreach f $fifo_files {
    if {![llength [get_files -quiet -of_objects [get_filesets async_fifo] $f]]} {
        add_files -norecurse -fileset async_fifo $f
    }
}
set_property top async_fifo_tb_top [get_filesets async_fifo]
set_property include_dirs [list $fifo_tb] [get_filesets async_fifo]
set_property -dict [list xsim.compile.xvlog.more_options {-L uvm} \
    xsim.elaborate.xelab.more_options {-L uvm}] [get_filesets async_fifo]
# Supply dependencies to existing benches that explicitly list the bridge.
foreach fs [get_filesets -filter {FILESET_TYPE == "SimulationSrcs"}] {
    if {![llength [get_files -quiet -of_objects $fs */ddr3_clock_domain.sv]]} {continue}
    foreach rel {interfaces/general/async_fifo_if.sv rtl/general/async_fifo.sv} {
        set f [file join $fifo_repo $rel]
        if {![llength [get_files -quiet -of_objects $fs $f]]} {add_files -norecurse -fileset $fs $f}
    }
    update_compile_order -fileset $fs
}
# Register the self-contained XDC directly, removing legacy script wrappers.
foreach rel {ip/DDR3/ddr3_clock_domain_constraints.tcl ip/general/async_fifo_constraints.tcl} {
    set old [get_files -quiet -of_objects [get_filesets constrs_1] [file join $fifo_repo $rel]]
    if {[llength $old]} {remove_files -fileset constrs_1 $old}
}
set general [file join $fifo_repo ip general async_fifo_constraints.xdc]
if {![llength [get_files -quiet -of_objects [get_filesets constrs_1] $general]]} {
    add_files -norecurse -fileset constrs_1 $general
}
set_property FILE_TYPE XDC [get_files $general]
set_property PROCESSING_ORDER LATE [get_files $general]
set_property USED_IN_SYNTHESIS false [get_files $general]
set_property USED_IN_IMPLEMENTATION true [get_files $general]
update_compile_order -fileset sources_1
update_compile_order -fileset async_fifo
