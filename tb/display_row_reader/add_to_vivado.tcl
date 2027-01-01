# Source from the RISC-V project to create the simulation fileset.
set row_tb_dir [file dirname [file normalize [info script]]]
set row_repo [file normalize [file join $row_tb_dir ../..]]
if {![llength [get_filesets -quiet display_row_reader]]} {
    create_fileset -simset display_row_reader
}
foreach rel {interfaces/DDR3/display_row_reader_if.sv rtl/DDR3/display_row_reader.sv} {
    set f [file join $row_repo $rel]
    if {![llength [get_files -quiet -of_objects [get_filesets sources_1] $f]]} {
        add_files -norecurse -fileset sources_1 $f
    }
}
update_compile_order -fileset sources_1
set row_files [concat \
    [list [file join $row_repo interfaces DDR3 display_row_reader_if.sv]] \
    [list [file join $row_repo rtl DDR3 display_row_reader.sv]] \
    [glob -directory $row_tb_dir *.sv *.svh]]
foreach row_file $row_files {
    if {![llength [get_files -quiet -of_objects [get_filesets display_row_reader] $row_file]]} {
        add_files -norecurse -fileset display_row_reader $row_file
    }
}
set_property top display_row_reader_tb_top [get_filesets display_row_reader]
set_property include_dirs [list $row_tb_dir] [get_filesets display_row_reader]
set_property -dict [list \
    xsim.compile.xvlog.more_options {-L uvm} \
    xsim.elaborate.xelab.more_options {-L uvm}] [get_filesets display_row_reader]
update_compile_order -fileset display_row_reader
