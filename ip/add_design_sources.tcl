# Register repository hardware sources without importing testbench/model files.
namespace eval design_sources {}
proc design_sources::collect {directory} {
    set result {}
    foreach path [lsort [glob -nocomplain -directory $directory *]] {
        if {[file isdirectory $path]} {
            set result [concat $result [collect $path]]
        } elseif {[string tolower [file extension $path]] in {.sv .v}} {
            lappend result [file normalize $path]
        }
    }
    return $result
}
set design_repo [file normalize [file join [file dirname [info script]] ..]]
set design_files {}
foreach directory {interfaces rtl synth} {
    set design_files [concat $design_files [design_sources::collect [file join $design_repo $directory]]]
}
set design_missing {}
foreach path $design_files {
    if {![llength [get_files -quiet -of_objects [get_filesets sources_1] $path]]} {
        lappend design_missing $path
    }
}
if {[llength $design_missing]} {add_files -norecurse -fileset sources_1 $design_missing}
foreach path $design_files {
    set objects [get_files -quiet -of_objects [get_filesets sources_1] $path]
    if {![llength $objects]} {error "Design source was not registered: $path"}
    if {[file extension $path] eq {.sv}} {set_property FILE_TYPE SystemVerilog $objects}
    set_property USED_IN_SYNTHESIS true $objects
    set_property USED_IN_IMPLEMENTATION true $objects
    if {[lsearch -exact [list_property [lindex $objects 0]] IS_ENABLED] >= 0} {
        set_property IS_ENABLED true $objects
    }
}
# Reusable direct-XDC registration, consolidated from the old component helpers.
foreach {design_rel design_order design_synthesis} {
    ip/general/system_clock.xdc NORMAL true
    ip/general/async_fifo_constraints.xdc LATE false
} {
    set design_xdc [file join $design_repo $design_rel]
    if {![llength [get_files -quiet -of_objects [get_filesets constrs_1] $design_xdc]]} {
        add_files -norecurse -fileset constrs_1 $design_xdc
    }
    set_property FILE_TYPE XDC [get_files $design_xdc]
    set_property USED_IN_SYNTHESIS $design_synthesis [get_files $design_xdc]
    set_property USED_IN_IMPLEMENTATION true [get_files $design_xdc]
    set_property PROCESSING_ORDER $design_order [get_files $design_xdc]
}
set_property top top [get_filesets sources_1]
update_compile_order -fileset sources_1
puts "DESIGN_SOURCES: [llength $design_files] repository hardware files registered; [llength $design_missing] added"
foreach path $design_missing {puts "ADDED_DESIGN_SOURCE: $path"}
