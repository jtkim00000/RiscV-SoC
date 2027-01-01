# Direct post-synthesis/implementation XDC for the four FIFOs in top.sv.
# Register in constrs_1 with PROCESSING_ORDER=LATE and USED_IN_SYNTHESIS=false.
# Only XDC commands and object queries: no source, foreach, or script wrappers.
# Each bound follows the source register's actual clock period.
# Keep these bounds active; blanket async clock groups would override them.

# CPU -> DDR requests
set_max_delay -datapath_only [get_property PERIOD [get_clocks -of_objects [get_pins -hierarchical -filter {NAME =~ *request_fifo/write_gray_reg*/C}]]] \
    -from [get_cells -hierarchical -filter {NAME =~ *request_fifo/write_gray_reg*}] \
    -to [get_cells -hierarchical -filter {NAME =~ *request_fifo/write_gray_meta_reg*}]
set_bus_skew [get_property PERIOD [get_clocks -of_objects [get_pins -hierarchical -filter {NAME =~ *request_fifo/write_gray_reg*/C}]]] \
    -from [get_cells -hierarchical -filter {NAME =~ *request_fifo/write_gray_reg*}] \
    -to [get_cells -hierarchical -filter {NAME =~ *request_fifo/write_gray_meta_reg*}]
set_max_delay -datapath_only [get_property PERIOD [get_clocks -of_objects [get_pins -hierarchical -filter {NAME =~ *request_fifo/read_gray_reg*/C}]]] \
    -from [get_cells -hierarchical -filter {NAME =~ *request_fifo/read_gray_reg*}] \
    -to [get_cells -hierarchical -filter {NAME =~ *request_fifo/read_gray_meta_reg*}]
set_bus_skew [get_property PERIOD [get_clocks -of_objects [get_pins -hierarchical -filter {NAME =~ *request_fifo/read_gray_reg*/C}]]] \
    -from [get_cells -hierarchical -filter {NAME =~ *request_fifo/read_gray_reg*}] \
    -to [get_cells -hierarchical -filter {NAME =~ *request_fifo/read_gray_meta_reg*}]

# DDR -> CPU responses
set_max_delay -datapath_only [get_property PERIOD [get_clocks -of_objects [get_pins -hierarchical -filter {NAME =~ *response_fifo/write_gray_reg*/C}]]] \
    -from [get_cells -hierarchical -filter {NAME =~ *response_fifo/write_gray_reg*}] \
    -to [get_cells -hierarchical -filter {NAME =~ *response_fifo/write_gray_meta_reg*}]
set_bus_skew [get_property PERIOD [get_clocks -of_objects [get_pins -hierarchical -filter {NAME =~ *response_fifo/write_gray_reg*/C}]]] \
    -from [get_cells -hierarchical -filter {NAME =~ *response_fifo/write_gray_reg*}] \
    -to [get_cells -hierarchical -filter {NAME =~ *response_fifo/write_gray_meta_reg*}]
set_max_delay -datapath_only [get_property PERIOD [get_clocks -of_objects [get_pins -hierarchical -filter {NAME =~ *response_fifo/read_gray_reg*/C}]]] \
    -from [get_cells -hierarchical -filter {NAME =~ *response_fifo/read_gray_reg*}] \
    -to [get_cells -hierarchical -filter {NAME =~ *response_fifo/read_gray_meta_reg*}]
set_bus_skew [get_property PERIOD [get_clocks -of_objects [get_pins -hierarchical -filter {NAME =~ *response_fifo/read_gray_reg*/C}]]] \
    -from [get_cells -hierarchical -filter {NAME =~ *response_fifo/read_gray_reg*}] \
    -to [get_cells -hierarchical -filter {NAME =~ *response_fifo/read_gray_meta_reg*}]

# UI -> pixel completed-row notifications
set_max_delay -datapath_only [get_property PERIOD [get_clocks -of_objects [get_pins -hierarchical -filter {NAME =~ *ready_rows/write_gray_reg*/C}]]] \
    -from [get_cells -hierarchical -filter {NAME =~ *ready_rows/write_gray_reg*}] \
    -to [get_cells -hierarchical -filter {NAME =~ *ready_rows/write_gray_meta_reg*}]
set_bus_skew [get_property PERIOD [get_clocks -of_objects [get_pins -hierarchical -filter {NAME =~ *ready_rows/write_gray_reg*/C}]]] \
    -from [get_cells -hierarchical -filter {NAME =~ *ready_rows/write_gray_reg*}] \
    -to [get_cells -hierarchical -filter {NAME =~ *ready_rows/write_gray_meta_reg*}]
set_max_delay -datapath_only [get_property PERIOD [get_clocks -of_objects [get_pins -hierarchical -filter {NAME =~ *ready_rows/read_gray_reg*/C}]]] \
    -from [get_cells -hierarchical -filter {NAME =~ *ready_rows/read_gray_reg*}] \
    -to [get_cells -hierarchical -filter {NAME =~ *ready_rows/read_gray_meta_reg*}]
set_bus_skew [get_property PERIOD [get_clocks -of_objects [get_pins -hierarchical -filter {NAME =~ *ready_rows/read_gray_reg*/C}]]] \
    -from [get_cells -hierarchical -filter {NAME =~ *ready_rows/read_gray_reg*}] \
    -to [get_cells -hierarchical -filter {NAME =~ *ready_rows/read_gray_meta_reg*}]

# pixel -> UI free-bank notifications
set_max_delay -datapath_only [get_property PERIOD [get_clocks -of_objects [get_pins -hierarchical -filter {NAME =~ *free_banks/write_gray_reg*/C}]]] \
    -from [get_cells -hierarchical -filter {NAME =~ *free_banks/write_gray_reg*}] \
    -to [get_cells -hierarchical -filter {NAME =~ *free_banks/write_gray_meta_reg*}]
set_bus_skew [get_property PERIOD [get_clocks -of_objects [get_pins -hierarchical -filter {NAME =~ *free_banks/write_gray_reg*/C}]]] \
    -from [get_cells -hierarchical -filter {NAME =~ *free_banks/write_gray_reg*}] \
    -to [get_cells -hierarchical -filter {NAME =~ *free_banks/write_gray_meta_reg*}]
set_max_delay -datapath_only [get_property PERIOD [get_clocks -of_objects [get_pins -hierarchical -filter {NAME =~ *free_banks/read_gray_reg*/C}]]] \
    -from [get_cells -hierarchical -filter {NAME =~ *free_banks/read_gray_reg*}] \
    -to [get_cells -hierarchical -filter {NAME =~ *free_banks/read_gray_meta_reg*}]
set_bus_skew [get_property PERIOD [get_clocks -of_objects [get_pins -hierarchical -filter {NAME =~ *free_banks/read_gray_reg*/C}]]] \
    -from [get_cells -hierarchical -filter {NAME =~ *free_banks/read_gray_reg*}] \
    -to [get_cells -hierarchical -filter {NAME =~ *free_banks/read_gray_meta_reg*}]

# FIFO payload bundled-data crossings
# A stored word is not consumable until its write pointer passes two read-clock
# synchronizer stages and the registered empty flag. Bound data to ONE receiving
# clock period; the synchronizer latency supplies settling margin.
# Group by receiving clock and select ONLY storage RAM primitives of our four
# FIFOs. This also handles payload RAM optimized away for a constant program.
# Local read-pointer paths and all Gray-pointer register paths remain timed.

# UI receivers
set_max_delay -datapath_only [get_property PERIOD [get_clocks -of_objects [get_pins -hierarchical -filter {NAME =~ *request_fifo/read_gray_reg*/C}]]] \
    -from [get_pins -hierarchical -filter {NAME =~ *request_fifo/memory_reg*/CLK || NAME =~ *response_fifo/memory_reg*/CLK || NAME =~ *ready_rows/memory_reg*/CLK || NAME =~ *free_banks/memory_reg*/CLK}] \
    -to [get_clocks -of_objects [get_pins -hierarchical -filter {NAME =~ *request_fifo/read_gray_reg*/C}]]

# CPU receivers
set_max_delay -datapath_only [get_property PERIOD [get_clocks -of_objects [get_pins -hierarchical -filter {NAME =~ *response_fifo/read_gray_reg*/C}]]] \
    -from [get_pins -hierarchical -filter {NAME =~ *request_fifo/memory_reg*/CLK || NAME =~ *response_fifo/memory_reg*/CLK || NAME =~ *ready_rows/memory_reg*/CLK || NAME =~ *free_banks/memory_reg*/CLK}] \
    -to [get_clocks -of_objects [get_pins -hierarchical -filter {NAME =~ *response_fifo/read_gray_reg*/C}]]

# Pixel receivers
set_max_delay -datapath_only [get_property PERIOD [get_clocks -of_objects [get_pins -hierarchical -filter {NAME =~ *ready_rows/read_gray_reg*/C}]]] \
    -from [get_pins -hierarchical -filter {NAME =~ *request_fifo/memory_reg*/CLK || NAME =~ *response_fifo/memory_reg*/CLK || NAME =~ *ready_rows/memory_reg*/CLK || NAME =~ *free_banks/memory_reg*/CLK}] \
    -to [get_clocks -of_objects [get_pins -hierarchical -filter {NAME =~ *ready_rows/read_gray_reg*/C}]]

# Calibration level CDC: exclude ONLY the first stage's asynchronous D input.
# calib_meta -> calib_sync remains a normally timed CPU-clock path.
set_false_path -to [get_pins -hierarchical -filter {NAME =~ *ddr3_clock_domain/calib_meta_reg/D}]

# Asynchronous assertion / synchronous release reset chains
# Exclude the external asynchronous reset inputs of the reset synchronizers,
# including both stages' CLR/PRE pins. Do NOT exclude their D/C pins or reset
# distribution from the final local stage to ordinary functional registers.
set_false_path -to [get_pins -hierarchical -filter {NAME =~ *request_fifo/*reset_pipe_reg*/CLR || NAME =~ *response_fifo/*reset_pipe_reg*/CLR || NAME =~ *ready_rows/*reset_pipe_reg*/CLR || NAME =~ *free_banks/*reset_pipe_reg*/CLR}]
set_false_path -to [get_pins -hierarchical -filter {NAME =~ *ddr3_clock_domain/cpu_reset_pipe_reg*/CLR}]
set_false_path -to [get_pins -hierarchical -filter {NAME =~ cpu/memory_reset_pipe_reg*/PRE}]
set_false_path -to [get_pins -hierarchical -filter {NAME =~ video_reset_pipe_reg*/PRE || NAME =~ display_ui_reset_pipe_reg*/PRE || NAME =~ reset_pipe_reg*/PRE}]
