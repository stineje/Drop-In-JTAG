rename ::repair_timing ::jtag_repair_timing_original

proc ::repair_timing {args} {
    if {[lsearch -exact $args -hold] >= 0 &&
        [lsearch -exact $args -max_buffer_percent] < 0} {
        lappend args -max_buffer_percent 60
        puts "HOLD_BUFFER_LIMIT_PERCENT: 60"
    }

    return [uplevel 1 \
        [list ::jtag_repair_timing_original {*}$args]]
}
