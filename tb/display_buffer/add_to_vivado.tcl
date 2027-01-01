# Source from the RISC-V Vivado project to register the buffer UVM bench.
set buffer_tb_dir [file dirname [file normalize [info script]]]
set buffer_repo [file normalize [file join $buffer_tb_dir ../..]]
foreach rel {interfaces/vga_hdmi/display_buffer_if.sv rtl/vga_hdmi/display_buffer.sv} {
    set f [file join $buffer_repo $rel]
    if {![llength [get_files -quiet -of_objects [get_filesets sources_1] $f]]} {
        add_files -norecurse -fileset sources_1 $f
    }
}
if {![llength [get_filesets -quiet display_buffer]]} {create_fileset -simset display_buffer}
set buffer_files [concat     [list [file join $buffer_repo interfaces vga_hdmi display_buffer_if.sv]]     [list [file join $buffer_repo rtl vga_hdmi display_buffer.sv]]     [glob -directory $buffer_tb_dir *.sv *.svh]]
foreach f $buffer_files {
    if {![llength [get_files -quiet -of_objects [get_filesets display_buffer] $f]]} {
        add_files -norecurse -fileset display_buffer $f
    }
}
set_property top display_buffer_tb_top [get_filesets display_buffer]
set_property include_dirs [list $buffer_tb_dir] [get_filesets display_buffer]
set_property -dict [list xsim.compile.xvlog.more_options {-L uvm} xsim.elaborate.xelab.more_options {-L uvm}] [get_filesets display_buffer]
update_compile_order -fileset sources_1
update_compile_order -fileset display_buffer
