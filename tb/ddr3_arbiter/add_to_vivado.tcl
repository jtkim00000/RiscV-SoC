# Source from the RISC-V project to add the arbiter and its UVM bench.
set arbiter_tb [file dirname [file normalize [info script]]]
set arbiter_repo [file normalize [file join $arbiter_tb ../..]]
if {![llength [get_filesets -quiet ddr3_arbiter]]} {create_fileset -simset ddr3_arbiter}
set arbiter_sources [list [file join $arbiter_repo interfaces DDR3 ddr3_arbiter_if.sv] \
    [file join $arbiter_repo rtl DDR3 ddr3_arbiter.sv]]
foreach f $arbiter_sources {
    if {![llength [get_files -quiet -of_objects [get_filesets sources_1] $f]]} {
        add_files -norecurse -fileset sources_1 $f
    }
}
foreach f [concat $arbiter_sources [glob -directory $arbiter_tb *.sv *.svh]] {
    if {![llength [get_files -quiet -of_objects [get_filesets ddr3_arbiter] $f]]} {
        add_files -norecurse -fileset ddr3_arbiter $f
    }
}
set_property top ddr3_arbiter_tb_top [get_filesets ddr3_arbiter]
set_property include_dirs [list $arbiter_tb] [get_filesets ddr3_arbiter]
set_property -dict [list xsim.compile.xvlog.more_options {-L uvm} \
    xsim.elaborate.xelab.more_options {-L uvm}] [get_filesets ddr3_arbiter]
update_compile_order -fileset sources_1
update_compile_order -fileset ddr3_arbiter
