# Source from the RISC-V project to create the simulation fileset.
set cdc_tb_dir [file dirname [file normalize [info script]]]
set cdc_repo [file normalize [file join $cdc_tb_dir ../..]]
if {![llength [get_filesets -quiet ddr3_clock_domain]]} {
    create_fileset -simset ddr3_clock_domain
}
# The bridge is a design source, so its interface must be a design source too.
set cdc_interface [file join $cdc_repo interfaces DDR3 ddr3_clock_domain_if.sv]
if {![llength [get_files -quiet -of_objects [get_filesets sources_1] $cdc_interface]]} {
    add_files -norecurse -fileset sources_1 $cdc_interface
}
foreach rel {interfaces/general/async_fifo_if.sv rtl/general/async_fifo.sv} {
    set f [file join $cdc_repo $rel]
    if {![llength [get_files -quiet -of_objects [get_filesets sources_1] $f]]} {
        add_files -norecurse -fileset sources_1 $f
    }
}
update_compile_order -fileset sources_1
set cdc_files [concat \
    [list [file join $cdc_repo interfaces general async_fifo_if.sv]] \
    [list [file join $cdc_repo rtl general async_fifo.sv]] \
    [list [file join $cdc_repo interfaces DDR3 ddr3_clock_domain_if.sv]] \
    [list [file join $cdc_repo rtl DDR3 ddr3_clock_domain.sv]] \
    [glob -directory $cdc_tb_dir *.sv *.svh]]
foreach cdc_file $cdc_files {
    if {![llength [get_files -quiet -of_objects [get_filesets ddr3_clock_domain] $cdc_file]]} {
        add_files -norecurse -fileset ddr3_clock_domain $cdc_file
    }
}
set_property top ddr3_clock_domain_tb_top [get_filesets ddr3_clock_domain]
set_property include_dirs [list $cdc_tb_dir] [get_filesets ddr3_clock_domain]
set_property -dict [list \
    xsim.compile.xvlog.more_options {-L uvm} \
    xsim.elaborate.xelab.more_options {-L uvm}] [get_filesets ddr3_clock_domain]
update_compile_order -fileset ddr3_clock_domain
