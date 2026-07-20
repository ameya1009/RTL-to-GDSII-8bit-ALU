# Synopsys Design Constraints (SDC) for 8-bit Synchronous ALU
# Target frequency: 500 MHz (2ns period)
set_units -time ns -resistance kOhm -capacitance pF -voltage V -current mA

create_clock -name clk -period 2.0 -waveform {0 1.0} [get_ports clk]

set_clock_uncertainty -setup 0.1 [get_clocks clk]
set_clock_uncertainty -hold 0.05 [get_clocks clk]
set_clock_transition 0.1 [get_clocks clk]

# I/O delays
set_input_delay -max 0.4 -clock clk [remove_from_collection [all_inputs] [get_ports clk]]
set_input_delay -min 0.1 -clock clk [remove_from_collection [all_inputs] [get_ports clk]]

set_output_delay -max 0.4 -clock clk [all_outputs]
set_output_delay -min 0.1 -clock clk [all_outputs]

# Environment attributes
set_driving_cell -lib_cell INVX1 [all_inputs]
set_load 0.05 [all_outputs]

# Operating conditions (Assume typical)
set_operating_conditions -max TT -max_library typical
