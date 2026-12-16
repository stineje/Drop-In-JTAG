set top chip_top
set osu gf180mcu_osu_sc_gp12t3v3

set target_library [list db/${osu}_TT_25C.ccs.db]
set link_dbs [glob db/gf180mcu_fd_io__*.db db/gf180mcu_ws_ip__*.db]
set synthetic_library [list dw_foundation.sldb]
set link_library "* $target_library $link_dbs $synthetic_library"

set search_path [concat [list . rtl rtl/JTAG-HDL] $search_path]
set_host_options -max_cores 4

file mkdir WORK out
define_design_lib WORK -path ./WORK

set files [list \
    rtl/JTAG-HDL/bsr_cell.sv \
    rtl/JTAG-HDL/bsr.sv \
    rtl/JTAG-HDL/synchronizer.sv \
    rtl/JTAG-HDL/tap_controller.sv \
    rtl/JTAG-HDL/instruction_register.sv \
    rtl/JTAG-HDL/bypass_register.sv \
    rtl/JTAG-HDL/device_identification_register.sv \
    rtl/JTAG-HDL/jtag_test_logic.sv \
    rtl/top_accum.sv \
    rtl/chip_core.sv \
    rtl/chip_top.sv]

puts "RTL_FILES: [llength $files]"

if {![analyze -format sverilog -lib WORK -define SYNTHESIS $files]} {
    puts "ERROR: RTL analysis failed"
    exit 1
}

if {[catch {elaborate $top -lib WORK} rc] || $rc == 0} {
    puts "ERROR: elaboration failed"
    exit 1
}

current_design $top

if {![link]} {
    puts "ERROR: link failed"
    exit 1
}

if {[catch {source rtl/chip_top.sdc} reason]} {
    puts "ERROR: SDC failed: $reason"
    exit 1
}

foreach clk_name {sysclk tck} {
    if {[sizeof_collection [get_clocks -quiet $clk_name]] != 1} {
        puts "ERROR: missing primary clock $clk_name"
        exit 1
    }
}

redirect out/precompile_clocks.rpt { report_clock }
redirect out/precompile_check_timing.rpt { check_timing }

foreach cell {lshifup lshifdown} {
    set du [get_lib_cells -quiet */${osu}__${cell}]
    if {[sizeof_collection $du] == 0} {
        puts "ERROR: missing library cell ${osu}__${cell}"
        exit 1
    }
    set_dont_use $du
}

set refs {gf180mcu_fd_io__* gf180mcu_ws_ip__*}
set keep_count 0
set keep_pins ""

foreach ref $refs {
    set cells [get_cells -quiet -hierarchical -filter "ref_name=~$ref"]
    set n [sizeof_collection $cells]
    if {$n > 0} {
        set_dont_touch $cells
        incr keep_count $n
        set keep_pins [add_to_collection $keep_pins [get_pins -quiet -of_objects $cells]]
    }
}

puts "PADRING_KEEP_BEFORE_COMPILE: $keep_count"

if {$keep_count != 77} {
    puts "ERROR: unexpected half-slot pad count"
    exit 1
}

set pad_nets [remove_from_collection -intersect \
    [get_nets -quiet -of_objects [get_ports *]] \
    [get_nets -quiet -of_objects $keep_pins]]

set_dont_touch $pad_nets

set phase_inv [get_cells -quiet i_chip_core/i_top_accum/jtag/fsm/tck_phase_inv]

if {[sizeof_collection $phase_inv] != 1} {
    puts "ERROR: clock phase inverter not found"
    exit 1
}

set_dont_touch $phase_inv

compile_ultra

set keep_after 0

foreach ref $refs {
    incr keep_after [sizeof_collection [get_cells -quiet -hierarchical -filter "ref_name=~$ref"]]
}

puts "PADRING_KEEP_AFTER_COMPILE: $keep_after"

if {$keep_after != $keep_count} {
    puts "ERROR: pad ring changed during compilation"
    exit 1
}

change_names -rules verilog -hierarchy

write_file -format verilog -hierarchy -output out/chip_top.vg
write_sdc out/chip_top.sdc

redirect out/timing.rpt { report_timing -max_paths 15 }
redirect out/hold.rpt { report_timing -delay_type min -max_paths 15 }
redirect out/area.rpt { report_area }
redirect out/qor.rpt { report_qor }
redirect out/check.rpt { check_design }
redirect out/check_timing.rpt { check_timing }
redirect out/clock.rpt { report_clock }

puts "STANDALONE_SYNTH_DONE"

quit
