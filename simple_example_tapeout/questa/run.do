# Launch from the directory containing rtl.f
set batch_mode [batch_mode]
if {$batch_mode} {
    onerror {quit -code 1 -force}
    onbreak {quit -code 1 -force}
}
if {![file isdirectory qreg_lib]} {vlib qreg_lib}
vlog +define+QUESTA_SCRIPT -sv -timescale 1ns/1ps -work qreg_lib -f rtl.f questa/tb_accum_jtag.sv
vsim -onfinish stop -voptargs=+acc qreg_lib.tb_accum_jtag
log -r /*
if {!$batch_mode} {
    add wave sim:/tb_accum_jtag/*
    add wave sim:/tb_accum_jtag/dut/acc_internal sim:/tb_accum_jtag/dut/dbgclk
    add wave sim:/tb_accum_jtag/dut/jtag/debug_state sim:/tb_accum_jtag/dut/jtag/fsm/State
}
run 10 us
if {$batch_mode} {
    if {[examine -radix unsigned sim:/tb_accum_jtag/done] != 1 ||
        [examine -radix unsigned sim:/tb_accum_jtag/errors] != 0} {
        quit -code 1 -force
    }
    quit -code 0 -force
}
if {!$batch_mode} {wave zoom full}
