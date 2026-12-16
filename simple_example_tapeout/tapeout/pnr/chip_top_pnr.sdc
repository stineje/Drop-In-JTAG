###################################################################

# Created by write_sdc on Wed Dec 16 11:30:30 2026

###################################################################
set sdc_version 2.1

set_units -time ns -resistance kOhm -capacitance pF -voltage V -current mA
set_load -pin_load 5 [get_ports {bidir_PAD[2]}]
set_load -pin_load 5 [get_ports {bidir_PAD[1]}]
set_load -pin_load 5 [get_ports {bidir_PAD[0]}]
create_clock [get_pins clk_pad/Y]  -name sysclk  -period 40  -waveform {0 20}
set_clock_uncertainty 0.2  [get_clocks sysclk]
create_clock [get_pins inputs_1__pad/Y]  -name tck  -period 1000  -waveform {0 500}
set_clock_uncertainty 1  [get_clocks tck]
set_input_delay -clock tck  -clock_fall  -max 100  [get_ports {input_PAD[2]}]
set_input_delay -clock tck  -clock_fall  -min 0  [get_ports {input_PAD[2]}]
set_input_delay -clock tck  -clock_fall  -max 100  [get_ports {input_PAD[3]}]
set_input_delay -clock tck  -clock_fall  -min 0  [get_ports {input_PAD[3]}]
set_output_delay -clock tck  -max 100  [get_ports {bidir_PAD[0]}]
set_output_delay -clock tck  -min 0  [get_ports {bidir_PAD[0]}]
set_output_delay -clock sysclk  -max 8  [get_ports {bidir_PAD[1]}]
set_output_delay -clock sysclk  -min 0  [get_ports {bidir_PAD[1]}]
set_output_delay -clock sysclk  -max 8  [get_ports {bidir_PAD[2]}]
set_output_delay -clock sysclk  -min 0  [get_ports {bidir_PAD[2]}]
set_input_transition -max 0.5  [get_ports clk_PAD]
set_input_transition -min 0.5  [get_ports clk_PAD]
set_input_transition -max 0.5  [get_ports rst_n_PAD]
set_input_transition -min 0.5  [get_ports rst_n_PAD]
set_input_transition -max 0.5  [get_ports {input_PAD[3]}]
set_input_transition -min 0.5  [get_ports {input_PAD[3]}]
set_input_transition -max 0.5  [get_ports {input_PAD[2]}]
set_input_transition -min 0.5  [get_ports {input_PAD[2]}]
set_input_transition -max 0.5  [get_ports {input_PAD[1]}]
set_input_transition -min 0.5  [get_ports {input_PAD[1]}]
set_input_transition -max 0.5  [get_ports {input_PAD[0]}]
set_input_transition -min 0.5  [get_ports {input_PAD[0]}]

# Conservative timing model for the TAP update event.
create_generated_clock -name update_ir -source [get_pins inputs_1__pad/Y] -divide_by 1 [get_pins U253/Y]
set_clock_uncertainty 1.0 [get_clocks update_ir]

# First-stage asynchronous synchronizer inputs.
set_false_path -to [get_pins i_chip_core_i_top_accum_jtag_logicrst_mid_reg/D]
set_false_path -to [get_pins i_chip_core_i_top_accum_jtag_dbgrst_mid_reg/D]
set_false_path -to [get_pins i_chip_core_i_top_accum_jtag_dbghalt_mid_reg/D]
set_false_path -to [get_pins i_chip_core_i_top_accum_jtag_dbgstep_mid_reg/D]
set_false_path -to [get_pins i_chip_core_i_top_accum_jtag_dbgresume_mid_reg/D]

# Targeted TAP gating hold exceptions.
set_false_path -hold -to [get_pins U274/A]
set_false_path -hold -to [get_pins U275/A]
set_false_path -hold -to [get_pins U276/A]
