# Source from the RISC-V project to create the simulation fileset.
set mau_tb_dir [file dirname [file normalize [info script]]]
set mau_repo [file normalize [file join $mau_tb_dir ../..]]
if {![llength [get_filesets -quiet memory_access_unit]]} {
    create_fileset -simset memory_access_unit
}
set mau_files [concat \
    [list [file join $mau_repo interfaces DDR3 memory_access_unit_if.sv]] \
    [list [file join $mau_repo rtl DDR3 memory_access_unit.sv]] \
    [glob -directory $mau_tb_dir *.sv *.svh]]
foreach mau_file $mau_files {
    if {![llength [get_files -quiet -of_objects [get_filesets memory_access_unit] $mau_file]]} {
        add_files -norecurse -fileset memory_access_unit $mau_file
    }
}
set_property top memory_access_unit_tb_top [get_filesets memory_access_unit]
set_property include_dirs [list $mau_tb_dir] [get_filesets memory_access_unit]
set_property -dict [list \
    xsim.compile.xvlog.more_options {-L uvm} \
    xsim.elaborate.xelab.more_options {-L uvm}] [get_filesets memory_access_unit]
update_compile_order -fileset memory_access_unit
