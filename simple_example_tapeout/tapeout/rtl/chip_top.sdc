create_clock -name sysclk -period 40.000 \
    [get_ports clk_PAD]

create_clock -name tck -period 1000.000 \
    [get_ports {input_PAD[1]}]

create_generated_clock -name dbg_clk \
    -source [get_ports clk_PAD] \
    -divide_by 1 \
    [get_pins i_chip_core/i_top_accum/jtag/dbg_clk]

create_generated_clock -name bsr_clk \
    -source [get_ports {input_PAD[1]}] \
    -divide_by 1 \
    [get_pins i_chip_core/i_top_accum/jtag/bsr_clk]

create_generated_clock -name idcode_clk \
    -source [get_ports {input_PAD[1]}] \
    -divide_by 1 -invert \
    [get_pins i_chip_core/i_top_accum/jtag/didr/clockDR]

create_generated_clock -name update_ir_clk \
    -source [get_ports {input_PAD[1]}] \
    -divide_by 1 \
    [get_pins i_chip_core/i_top_accum/jtag/fsm/updateIR]

set_clock_uncertainty 0.2 [get_clocks sysclk]
set_clock_uncertainty 1.0 [get_clocks tck]

set_input_delay -clock tck -clock_fall -max 100.0 \
    [get_ports {input_PAD[2] input_PAD[3]}]

set_input_delay -clock tck -clock_fall -min 0.0 \
    [get_ports {input_PAD[2] input_PAD[3]}]

set_output_delay -clock tck -max 100.0 \
    [get_ports {bidir_PAD[0]}]

set_output_delay -clock tck -min 0.0 \
    [get_ports {bidir_PAD[0]}]

set_output_delay -clock sysclk -max 8.0 \
    [get_ports {bidir_PAD[1] bidir_PAD[2]}]

set_output_delay -clock sysclk -min 0.0 \
    [get_ports {bidir_PAD[1] bidir_PAD[2]}]
