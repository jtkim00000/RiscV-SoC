# Source from the RISC-V Vivado project.
set timing_repo [file normalize [file join [file dirname [info script]] ../..]]
set timing_rtl {
    interfaces/vga_hdmi/display_bank_controller_if.sv
    rtl/vga_hdmi/display_bank_controller.sv
    rtl/vga_hdmi/horizontal_counter.sv
    rtl/vga_hdmi/vertical_counter.sv
    rtl/vga_hdmi/vga_sync.sv
    rtl/vga_hdmi/pixel_mapper.sv
    rtl/vga_hdmi/display_pixel_timing.sv
}
if {![llength [get_filesets -quiet display_pixel_timing]]} {
    create_fileset -simset display_pixel_timing
}
foreach rel $timing_rtl {
    set f [file join $timing_repo $rel]
    if {![llength [get_files -quiet -of_objects [get_filesets sources_1] $f]]} {
        add_files -norecurse -fileset sources_1 $f
    }
}
foreach rel [concat $timing_rtl {tb/display_pixel_timing/display_pixel_timing_tb.sv}] {
    set f [file join $timing_repo $rel]
    if {![llength [get_files -quiet -of_objects [get_filesets display_pixel_timing] $f]]} {
        add_files -norecurse -fileset display_pixel_timing $f
    }
}
set_property top display_pixel_timing_tb [get_filesets display_pixel_timing]
update_compile_order -fileset sources_1
update_compile_order -fileset display_pixel_timing
