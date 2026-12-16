###################################################################

# Created by write_sdc on Wed Dec 16 11:30:30 2026

###################################################################
set sdc_version 2.1

set_units -time ns -resistance kOhm -capacitance pF -voltage V -current mA
set_load -pin_load 5 [get_ports {bidir_PAD[2]}]
set_load -pin_load 5 [get_ports {bidir_PAD[1]}]
set_load -pin_load 5 [get_ports {bidir_PAD[0]}]
create_clock [get_ports clk_PAD]  -name sysclk  -period 40  -waveform {0 20}
set_clock_uncertainty 0.2  [get_clocks sysclk]
create_clock [get_ports {input_PAD[1]}]  -name tck  -period 1000  -waveform {0 500}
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
