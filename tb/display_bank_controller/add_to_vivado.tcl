# Source from the RISC-V project to create the simulation fileset.
set bank_tb_dir [file dirname [file normalize [info script]]]
set bank_repo [file normalize [file join $bank_tb_dir ../..]]
if {![llength [get_filesets -quiet display_bank_controller]]} {
    create_fileset -simset display_bank_controller
}
foreach rel {interfaces/vga_hdmi/display_bank_controller_if.sv rtl/vga_hdmi/display_bank_controller.sv} {
    set f [file join $bank_repo $rel]
    if {![llength [get_files -quiet -of_objects [get_filesets sources_1] $f]]} {
        add_files -norecurse -fileset sources_1 $f
    }
}
update_compile_order -fileset sources_1
set bank_files [concat \
    [list [file join $bank_repo interfaces vga_hdmi display_bank_controller_if.sv]] \
    [list [file join $bank_repo rtl vga_hdmi display_bank_controller.sv]] \
    [glob -directory $bank_tb_dir *.sv *.svh]]
foreach bank_file $bank_files {
    if {![llength [get_files -quiet -of_objects [get_filesets display_bank_controller] $bank_file]]} {
        add_files -norecurse -fileset display_bank_controller $bank_file
    }
}
set_property top display_bank_controller_tb_top [get_filesets display_bank_controller]
set_property include_dirs [list $bank_tb_dir] [get_filesets display_bank_controller]
set_property -dict [list \
    xsim.compile.xvlog.more_options {-L uvm} \
    xsim.elaborate.xelab.more_options {-L uvm}] [get_filesets display_bank_controller]
update_compile_order -fileset display_bank_controller
