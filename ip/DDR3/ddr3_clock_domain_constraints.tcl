# Add this Tcl file to constrs_1 with PROCESSING_ORDER=LATE. In non-project
# flows use read_xdc -unmanaged, so the object-matching loops are executed.
# Do not put blanket asynchronous clock-group/false-path exceptions across
# these Gray buses: those exceptions would override these max-delay bounds.
# KEEP on the source Gray registers preserves their names and all bits.

    foreach pointer {req_write req_read rsp_write rsp_read} {
        set source_pattern [format {(^|.*/)%s_gray_reg\[[0-9]+\]$} $pointer]
        set source_cells [get_cells -quiet -hierarchical -regexp $source_pattern]
        if {![llength $source_cells]} {continue}
        # RTL_REG pins are not mapped timing endpoints. Apply after synthesis.
        if {[string match RTL* [get_property REF_NAME [lindex $source_cells 0]]]} {continue}
        set parents {}
        foreach source_name [get_property NAME $source_cells] {
            set slash [string last / $source_name]
            set prefix [string range $source_name 0 $slash]
            if {[lsearch -exact $parents $prefix] < 0} {lappend parents $prefix}
        }
        foreach prefix $parents {
            set sources [get_cells -quiet -hierarchical -filter [format {NAME =~ %s%s_gray_reg*} $prefix $pointer]]
            set targets [get_cells -quiet -hierarchical -filter [format {NAME =~ %s%s_gray_meta_reg*} $prefix $pointer]]
            if {![llength $sources] || ![llength $targets]} {
                error "Missing DDR3 Gray CDC registers: ${prefix}${pointer}"
            }
            set clocks [get_clocks -quiet -of_objects [get_pins -of_objects $sources -filter {REF_PIN_NAME == C}]]
            if {![llength $clocks]} {
                error "Define the source clock before DDR3 CDC constraints: ${prefix}${pointer}"
            }
            set period 1.0e9
            foreach clock $clocks {
                set candidate [get_property PERIOD $clock]
                if {$candidate < $period} {set period $candidate}
            }
            set from_pins [get_pins -of_objects $sources -filter {REF_PIN_NAME == Q}]
            set to_pins [get_pins -of_objects $targets -filter {REF_PIN_NAME == D}]
            set_max_delay -datapath_only $period -from $from_pins -to $to_pins
            set_bus_skew $period -from $from_pins -to $to_pins
        }
    }
