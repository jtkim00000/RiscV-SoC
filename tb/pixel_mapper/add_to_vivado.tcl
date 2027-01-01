# Source from the RISC-V Vivado project to add the imported UVM testbench.
set pm_tb_dir [file dirname [file normalize [info script]]]
set pm_repo [file normalize [file join $pm_tb_dir ../..]]
if {![llength [get_filesets -quiet pixel_mapper]]} {
    create_fileset -simset pixel_mapper
}
set pm_files [concat \
    [list [file join $pm_repo interfaces vga_hdmi pixel_mapper_if.sv]] \
    [list [file join $pm_repo rtl vga_hdmi pixel_mapper.sv]] \
    [glob -directory $pm_tb_dir *.sv *.svh]]
foreach pm_file $pm_files {
    if {![llength [get_files -quiet -of_objects [get_filesets pixel_mapper] $pm_file]]} {
        add_files -norecurse -fileset pixel_mapper $pm_file
    }
}
set_property top pixel_mapper_tb_top [get_filesets pixel_mapper]
set_property include_dirs [list $pm_tb_dir] [get_filesets pixel_mapper]
set_property -dict [list \
    xsim.compile.xvlog.more_options {-L uvm} \
    xsim.elaborate.xelab.more_options {-L uvm}] [get_filesets pixel_mapper]
update_compile_order -fileset pixel_mapper
