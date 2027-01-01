# FPGA RISC-V System-on-Chip

This project aims to build a complete computer centered around a custom 32-bit RV32IM RISC-V CPU implemented on a Xilinx Spartan-7 FPGA with DDR3 SDRAM, a memory-mapped 640x480 px framebuffer displayed over HDMI, UART communication, and keyboard input through memory-mapped peripherals.

Custom hardware is written in SystemVerilog RTL and verified through UVM testbenches and program-level simulations, with synthesis and implementation performed in Vivado.

<!-- ## Table of Contents 
- [Results](#results)
- [Central Processing Unit](#central-processing-unit)
- [DDR3 SDRAM](#ddr3-sdram)
- [UART Communication](#uart-communication)
- [Video Graphics Array](#video-graphics-array)
- [Keyboard Input](#keyboard-input)

## Results

## Central Processing Unit

## DDR3 SDRAM

## UART Communication

## Video Graphics Array

## Keyboard Input

## Showcase Programs

Place future FPGA demonstration programs in `showcase_programs/`. CPU regression
programs remain in `tb/programs/`.

Select one little-endian byte-format hex image in the open Vivado project's Tcl
Console (replace `your_program.hex` with an existing file):

```tcl
source {C:/Users/jance/Documents/Github/RiscV-SoC/ip/programs/program_memory.tcl}
program_memory::select {showcase_programs/your_program.hex}
```

The helper generates four instruction-memory banks inside the Vivado project and
refreshes them before synthesis. The instruction ROM currently holds 2048 bytes.
No showcase program is selected after the repository cleanup; choose a new image
before the next hardware build. The seven-segment displays show the original counter.

## Vivado Helpers

- `ip/add_design_sources.tcl`: register hardware sources and clock/CDC XDC files.
- `ip/DDR3/import_ddr3.tcl` and `ddr3_subsystem.tcl`: recreate the reusable DDR3
  subsystem, including the corrected auxiliary-reset polarity.
- `ip/DDR3/enable_calibration_ila.tcl`: configure the optional calibration ILA;
  `write_calibration_probes.tcl` exports its matching LTX after bitstream generation.
- `ip/programs/program_memory.tcl`: split and select a program image.
- `tb/*/add_to_vivado.tcl`: register individual simulation/testbench sources.

These setup scripts do not launch synthesis, implementation, or bitstream generation. -->
