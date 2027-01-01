# Create an isolated simulation fileset; behavioral IP models are simulation-only.
set system_repo [file normalize [file join [file dirname [info script]] ../..]]
if {![llength [get_filesets -quiet display_system]]} {create_fileset -simset display_system}
set_property SOURCE_SET {} [get_filesets display_system]
foreach rel {
    rtl/specific/mul.sv
    interfaces/DDR3/ddr3_arbiter_if.sv
    interfaces/DDR3/ddr3_clock_domain_if.sv
    interfaces/DDR3/display_row_reader_if.sv
    interfaces/DDR3/memory_access_unit_if.sv
    interfaces/FIFO/fifo_receiver_if.sv
    interfaces/general/adder_if.sv
    interfaces/general/async_fifo_if.sv
    interfaces/general/mux_if.sv
    interfaces/general/sram_if.sv
    interfaces/pipeline/EX_MEM_if.sv
    interfaces/pipeline/forwarding_unit_if.sv
    interfaces/pipeline/ID_EX_if.sv
    interfaces/pipeline/IF_ID_if.sv
    interfaces/pipeline/MEM_WB_if.sv
    interfaces/pipeline/stalling_unit_if.sv
    interfaces/specific/alu_if.sv
    interfaces/specific/control_unit_if.sv
    interfaces/specific/immediate_generator_if.sv
    interfaces/specific/mul_if.sv
    interfaces/specific/pc_if.sv
    interfaces/specific/register_file_if.sv
    interfaces/UART/uart_receiver_if.sv
    interfaces/UART/uart_transmitter_if.sv
    interfaces/vga_hdmi/display_bank_controller_if.sv
    interfaces/vga_hdmi/display_buffer_if.sv
    interfaces/vga_hdmi/pixel_mapper_if.sv
    interfaces/vga_hdmi/vga_wrapper_if.sv
    rtl/general/adder.sv
    rtl/general/async_fifo.sv
    rtl/general/byte_ram.sv
    rtl/general/mux.sv
    rtl/general/sram.sv
    rtl/specific/alu.sv
    rtl/specific/control_unit.sv
    rtl/specific/immediate_generator.sv
    rtl/specific/pc.sv
    rtl/specific/register_file.sv
    rtl/pipeline/EX_MEM.sv
    rtl/pipeline/forwarding_unit.sv
    rtl/pipeline/ID_EX.sv
    rtl/pipeline/IF_ID.sv
    rtl/pipeline/MEM_WB.sv
    rtl/pipeline/stalling_unit.sv
    rtl/DDR3/ddr3_clock_domain.sv
    rtl/DDR3/memory_access_unit.sv
    rtl/DDR3/ddr3_arbiter.sv
    rtl/DDR3/display_row_reader.sv
    rtl/vga_hdmi/display_bank_controller.sv
    rtl/vga_hdmi/display_buffer.sv
    rtl/vga_hdmi/display_pixel_timing.sv
    rtl/vga_hdmi/horizontal_counter.sv
    rtl/vga_hdmi/pixel_mapper.sv
    rtl/vga_hdmi/vertical_counter.sv
    rtl/vga_hdmi/vga_sync.sv
    rtl/vga_hdmi/vga_wrapper.sv
    rtl/cpu.sv
    synth/clock_counter/bcd_anode.sv
    synth/clock_counter/bcd_cathodes.sv
    synth/clock_counter/clock_counter.sv
    synth/clock_counter/counter_clock_div.sv
    synth/top.sv
    tb/display_system/display_system_models.sv
    tb/display_system/display_system_tb.sv
} {
    set f [file join $system_repo $rel]
    if {![llength [get_files -quiet -of_objects [get_filesets display_system] $f]]} {
        add_files -norecurse -fileset display_system $f
    }
}
set_property top display_system_tb [get_filesets display_system]
update_compile_order -fileset display_system
