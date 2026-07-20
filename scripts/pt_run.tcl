# PrimeTime Static Timing Analysis Script
set search_path [list . /tools/synopsys/libs/tsmc28/lib]
set link_path "* tsmc28_typ.db"

# Read Netlist
read_verilog ../netlist/alu_routed.v
current_design alu
link

# Read SDC and SDF
read_sdc ../netlist/alu_synth.sdc
read_sdf ../netlist/alu_routed.sdf

# Update Timing
update_timing

# Reports
report_timing -delay_type max -max_paths 10 > ../reports/timing_report.txt
report_timing -delay_type min -max_paths 10 >> ../reports/timing_report.txt
report_power > ../reports/power_report.txt
