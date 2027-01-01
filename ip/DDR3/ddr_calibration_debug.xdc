# Debug monitor only: independent status levels and handshake synchronizers.
# Do not cut paths between either synchronizer's first and second stage.
set_false_path -to [get_pins -hierarchical -filter {NAME =~ *calibration_monitor/status_meta_reg*/D || NAME =~ *calibration_monitor/request_meta_reg/D || NAME =~ *calibration_monitor/ack_meta_reg/D}]

# Async assertion of the two local reset-release pipelines only.
set_false_path -to [get_pins -hierarchical -filter {NAME =~ *calibration_monitor/debug_reset_pipe_reg*/CLR || NAME =~ *calibration_monitor/ui_reset_pipe_reg*/CLR}]

# Coherent bundled snapshot. The UI holds this payload until the debug side has
# sampled it. Ack passes two synchronizers before sampling, providing settling
# margin. Bound the payload datapath to one 100 MHz receiving-clock period.
# Start at the source register clock pins to retain the C-to-Q timing arcs
# and avoid path segmentation; -datapath_only removes inter-clock skew.
set_max_delay -datapath_only 10.000 \
    -from [get_pins -hierarchical -filter {NAME =~ *calibration_monitor/ui_snapshot_reg*/C}] \
    -to [get_pins -hierarchical -filter {NAME =~ *calibration_monitor/sample_flags_reg*/D || NAME =~ *calibration_monitor/sample_state_reg*/D}]

# Global BD synthesis exposes the MIG temperature-monitor CDC to methodology
# checks. Temperature is produced on the independent 200 MHz reference clock
# and captured by the existing MIG synchronizer on the DDR UI clock.
# Retain MIG's 20 ns bound, but exclude meaningless inter-oscillator clock skew.
# Scope this to the first temperature synchronizer stage, not the whole clocks.
set_max_delay -datapath_only 20.000 \
    -from [get_pins -hierarchical -filter {NAME =~ */mig_7series_0/*/temp_mon_enabled.u_tempmon/xadc_supplied_temperature.temperature_reg*/C}] \
    -to [get_pins -hierarchical -filter {NAME =~ */mig_7series_0/*/temp_mon_enabled.u_tempmon/device_temp_sync_r1_reg*/D}]
