# One editable little-endian byte image; bank files are generated build artifacts.
namespace eval program_memory {
    variable repo [file normalize [file join [file dirname [info script]] ../..]]
    variable library [file normalize [info script]]
}

proc program_memory::write_if_changed {path contents} {
    if {[file exists $path]} {
        set f [open $path r]
        set old [read $f]
        close $f
        if {$old eq $contents} {return}
    }
    set f [open $path w]
    fconfigure $f -translation lf
    puts -nonewline $f $contents
    close $f
}

proc program_memory::split {source output_dir} {
    set source [file normalize $source]
    if {![file isfile $source]} {error "Program image does not exist: $source"}
    set f [open $source r]
    set contents [read $f]
    close $f
    regsub -all {/\*([^*]|\*+[^*/])*\*+/} $contents { } contents
    regsub -all {//[^\n]*} $contents { } contents
    set image {}
    # NOP padding preserves safe speculative instruction fetch past the program.
    for {set word 0} {$word < 512} {incr word} {lappend image 13 00 00 00}
    set offset 0
    set count 0
    set end 0
    foreach token [regexp -all -inline {\S+} $contents] {
        if {[regexp {^@([0-9a-fA-F]+)$} $token -> address]} {
            scan $address %x offset
            if {$offset < 0 || $offset >= 2048} {error "Program address outside 2048-byte ROM: $token"}
            continue
        }
        if {![regexp {^[0-9a-fA-F]{1,2}$} $token]} {
            error "Expected a hexadecimal BYTE, got '$token' in $source"
        }
        if {$offset >= 2048} {error "Program exceeds the 2048-byte instruction ROM"}
        scan $token %x value
        lset image $offset [format %02x $value]
        incr offset
        incr count
        if {$offset > $end} {set end $offset}
    }
    if {$count == 0} {error "Program image is empty: $source"}
    if {$end % 4 != 0} {error "Program image must end on a four-byte instruction boundary"}
    file mkdir $output_dir
    set paths {}
    for {set bank 0} {$bank < 4} {incr bank} {
        set bytes {}
        for {set word 0} {$word < 512} {incr word} {
            lappend bytes [lindex $image [expr {$word*4+$bank}]]
        }
        set path [file normalize [file join $output_dir bank${bank}.hex]]
        write_if_changed $path "[join $bytes \n]\n"
        lappend paths $path
    }
    puts "PROGRAM_MEMORY: $source -> four banks ($count supplied bytes, 2048-byte ROM)"
    return $paths
}

proc program_memory::select {source} {
    variable repo
    variable library
    if {[file pathtype $source] eq "relative"} {set source [file join $repo $source]}
    set source [file normalize $source]
    set output_dir [file join [get_property DIRECTORY [current_project]] .program_memory]
    set paths [split $source $output_dir]

    # Keep the CPU/SRAM four-bank RTL parameters unchanged.
    set settings {}
    foreach setting [get_property generic [get_filesets sources_1]] {
        if {![regexp {^PROGRAM_INIT_FILE[0-3]=} $setting]} {lappend settings $setting}
    }
    for {set bank 0} {$bank < 4} {incr bank} {
        lappend settings [format {PROGRAM_INIT_FILE%d="%s"} $bank [lindex $paths $bank]]
    }
    set_property generic $settings [get_filesets sources_1]
    set new_files {}
    foreach path [concat [list $source] $paths] {
        if {![llength [get_files -quiet -of_objects [get_filesets sources_1] $path]]} {
            lappend new_files $path
        }
    }
    if {[llength $new_files]} {add_files -norecurse -fileset sources_1 $new_files}
    set files [get_files -of_objects [get_filesets sources_1] [concat [list $source] $paths]]
    set_property FILE_TYPE {Memory Initialization Files} $files
    set_property USED_IN_SYNTHESIS true $files

    # Regenerate before EVERY actual top-level synthesis. Preserve an existing
    # user pre-hook by chaining it, and do not chain this generated hook to itself.
    set run [get_runs synth_1]
    set hook [file normalize [file join $output_dir before_synthesis.tcl]]
    set previous [get_property STEPS.SYNTH_DESIGN.TCL.PRE $run]
    set record [file join $output_dir previous_hook.txt]
    if {$previous eq $hook} {
        set previous {}
        if {[file exists $record]} {
            set f [open $record r]
            set previous [lindex [read $f] 0]
            close $f
        }
    }
    write_if_changed $record [list $previous]
    set script "# Generated instruction-memory preparation hook.\n"
    if {$previous ne {}} {append script [list source $previous] "\n"}
    append script [list source $library] "\n"
    append script [list program_memory::split $source $output_dir] "\n"
    write_if_changed $hook $script
    set_property STEPS.SYNTH_DESIGN.TCL.PRE $hook $run
    update_compile_order -fileset sources_1
    puts "PROGRAM_SELECTED: edit $source; synthesis regenerates banks in $output_dir"
}
