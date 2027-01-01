# FPGA RISC-V System-on-Chip

This project aims to build a complete computer centered around a custom 32-bit RV32IM RISC-V CPU implemented on a Xilinx Spartan-7 FPGA with DDR3 SDRAM, a memory-mapped 640x480 px framebuffer displayed over HDMI, UART communication, and keyboard input through memory-mapped peripherals.

Custom hardware is written in SystemVerilog RTL and verified through UVM testbenches and program-level simulations, with synthesis and implementation performed in Vivado.


Program Workflow:
powershell -NoProfile -ExecutionPolicy Bypass -File .\showcase_programs\build.ps1 my_program
set image {C:/Users/jance/Documents/Github/RiscV-SoC/showcase_programs/machine_code/large_game_of_life.hex}
add_files -norecurse -fileset sources_1 $image
set_property FILE_TYPE {Memory Initialization Files} [get_files $image]
set_property generic {} [get_filesets sources_1]
get_property generic [get_filesets sources_1]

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

## Vivado Helpers

- `ip/add_design_sources.tcl`: register hardware sources and clock/CDC XDC files.
- `ip/DDR3/import_ddr3.tcl` and `ddr3_subsystem.tcl`: recreate the reusable DDR3
  subsystem, including the corrected auxiliary-reset polarity.
- `ip/DDR3/enable_calibration_ila.tcl`: configure the optional calibration ILA;
  `write_calibration_probes.tcl` exports its matching LTX after bitstream generation.
- `tb/*/add_to_vivado.tcl`: register individual simulation/testbench sources.

These setup scripts do not launch synthesis, implementation, or bitstream generation. -->

<!-- ## Baked Program Images

```text
showcase_programs/
  c/             # C sources
  assembly/      # Assembly references
  machine_code/  # Hex images loaded into instruction memory
```

Select a program by editing **one parameter** near the top of `synth/top.sv`:

```systemverilog
//parameter string PROGRAM_INIT_FILE = "C:/Users/jance/Documents/Github/RiscV-SoC/showcase_programs/machine_code/display_gradient.hex";
```

The path passes through CPU and SRAM parameters to `$readmemh` in `byte_ram.sv`.
Each bank takes byte `4*row + bank` from that same file during initialization.
There are no generated bank files, splitting scripts, or program-loading Tcl steps.
Use an absolute path to avoid differences between Vivado and simulation working
directories. If the repository moves, update this parameter.

Images use **one two-digit hex token per byte, in little-endian order**; four
bytes may share a line. For example, instruction `00108093` is `93 80 10 00`.
`counter.hex` is a hand-written smoke test that repeatedly increments CPU register
x1. It does not write the framebuffer or drive the seven-segment counter.
The instruction memory holds 8192 bytes (2048 RV32IM instructions), starts at
address zero, and pads unspecified locations with `00000013` NOPs.
New builds end at byte address `@00001fff`; these directives are byte addresses,
not instruction indices. Existing smaller images ending at `@000007ff` remain
valid: the larger memory's unused locations are initialized to NOPs.

After changing the image, rerun synthesis, implementation, timing checks, and
bitstream generation yourself, then program the FPGA. The file contents become
part of the bitstream; BTN0 resets execution but does not reload a host file.
Existing regressions that inject instructions hierarchically explicitly disable
the top-level image with `PROGRAM_INIT_FILE=""` and `REQUIRE_PROGRAM_INIT=0`.

The four-bank compatibility parameters remain inside CPU/SRAM for existing users;
the board top uses the single complete image. Ordinary data RAM has no image by default.
Vivado supports file initialization with `$readmemh`:
[AMD synthesis documentation](https://docs.amd.com/r/en-US/ug901-vivado-synthesis/Loading-Memory-Contents-With-File-I/O-Tasks).


## Compile C Display Programs

From the repository's VS Code PowerShell terminal:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\showcase_programs\build.ps1 display_gradient
```

The build discovers the RISC-V GCC bundled with AMD tools (currently GCC 13.4.0).
Its `riscv64-unknown-elf` filename also supports RV32 via explicit `-march=rv32im
-mabi=ilp32`. An alternate installation can be selected with `-ToolchainBin`.
This command compiles software only; it never launches Vivado build runs.

| File | Purpose |
| --- | --- |
| `showcase_programs/c/display_gradient.c` | Editable C source |
| `showcase_programs/assembly/display_gradient.s` | Compiler-generated assembly |
| `showcase_programs/assembly/display_gradient.disasm` | Final linked instructions, addresses, and encodings |
| `showcase_programs/machine_code/display_gradient.hex` | Validated byte image for `$readmemh` |
| `showcase_programs/assembly/startup.S` | Editable reset entry, stack setup, BSS clearing, and return loop |
| `showcase_programs/linker.ld` | Editable memory layout and size assertions |

ELF, binary, and map files are under `.build/showcase_programs/` and ignored by Git.
Assembly and hex outputs are overwritten by each successful build; make ordinary
program changes in the C source. Wait for the build's PASS message before using
an image. Failed builds do not publish a replacement hex file.

The display is currently a **64x48 grid scaled to 640x480**, one 32-bit cell per
four bytes. The low 24 bits hold `0xRRGGBB`. The reader's base is `0x4000`, so
cell `(x,y)` occupies byte address `0x4000 + 4*(y*64+x)`. In C:

```c
volatile uint32_t *const framebuffer = (volatile uint32_t *)(uintptr_t)0x4000u;
framebuffer[y * 64u + x] = 0x00ffffffu;  // ordinary SW
uint32_t pixel = framebuffer[y * 64u + x]; // ordinary LW
```

This is an ordinary DDR framebuffer region shared with the display reader.
No special CPU opcode or library is involved. `volatile` preserves these accesses
for the external display observer; it is not a general hardware memory barrier.
This first program relies on the current uncached, blocking, ordered memory path.
Drawing is not double-buffered, so intermediate updates may be visible.

The build uses freestanding C without libc/OS startup, PIC, small-data/gp
addressing, unaligned accesses, or linker relaxation. Startup at PC zero sets
the 16-byte-aligned stack to `0x10000`, clears BSS in DDR starting at `0x8000`,
calls `main`, and loops after return. It never exits through ECALL/EBREAK.
The framebuffer occupies `0x4000..0x6fff`; the linker reserves `0xf000..0xffff`
for the stack. Larger display dimensions require revisiting this RAM layout.

`-march=rv32im` does **not** exclude FENCE or SYSTEM instructions by itself.
The build additionally checks every linked 32-bit instruction against the CPU's
implemented encodings and rejects SYSTEM/CSR, ECALL, EBREAK, FENCE/FENCE.I,
compressed, atomic, floating-point, and other unsupported instructions. Avoid
atomics, OS calls, and inline assembly requiring these features. New instruction
support in RTL should be reflected in the whitelist in `build.ps1`.

The present boot flow supports code and zero-initialized globals, plus ordinary
stack/local variables. Initialized global variables, string literals, and constant
tables need a separate data-image/DDR initialization path, because CPU loads cannot
read instruction ROM. The linker deliberately rejects those sections for now.
Do not treat this as a general libc/runtime environment yet.

`top.sv` now selects `display_gradient.hex`. After compiling changes, rerun
synthesis, implementation/timing checks, bitstream generation, and programming
yourself to update the baked program. BTN0 restarts the C program from `_start`.

References: [GCC RISC-V options](https://gcc.gnu.org/onlinedocs/gcc/RISC-V-Options.html),
[GCC volatile semantics](https://gcc.gnu.org/onlinedocs/gcc/Volatiles.html). -->


The board top and CPU now default to **8 KiB instruction memory** (2,048 fixed-width
instructions), implemented as four 2,048-byte LUTRAM banks. `sram.SIZE_BYTES`
controls capacity per instance and retains a 2 KiB default for existing SRAM tests.
The CPU passes `INSTRUCTION_BYTES` to its instruction-memory instance explicitly.
The linker and build-script limit are both 8 KiB. DDR data, stack, framebuffer,
and grid dimensions are unchanged by this expansion.

This source change does not modify the running FPGA. It takes effect only after
you choose to rebuild synthesis/implementation/bitstream and program the board.
Inspect resource use and timing on that build; simulation does not establish
hardware fit or timing closure for the larger memory.
