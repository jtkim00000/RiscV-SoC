# Runs only after the user generates a bitstream. No build is launched here.
set calibration_ltx [file join [pwd] ddr_calibration.ltx]
write_debug_probes -force $calibration_ltx
puts "DDR_CALIBRATION_PROBES: $calibration_ltx"
