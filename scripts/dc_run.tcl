# Design Compiler Synthesis Script
set search_path [list . /tools/synopsys/libs/tsmc28/lib]
set target_library tsmc28_typ.db
set link_library "* $target_library"

set DESIGN_NAME "alu"

# Read RTL
analyze -format verilog [list ../rtl/alu.v]
elaborate $DESIGN_NAME
current_design $DESIGN_NAME

# Link and check
link
check_design

# Read Constraints
source ../constraints/alu.sdc

# Compile
compile_ultra -no_autoungroup -exact_map

# Reports
report_timing > ../reports/timing_report_dc.txt
report_area > ../reports/area_report_dc.txt
report_power > ../reports/power_report_dc.txt
report_qor > ../reports/qor_report_dc.txt

# Export
write_file -format verilog -hierarchy -output ../netlist/alu_synth.v
write_sdc ../netlist/alu_synth.sdc
write_sdf ../netlist/alu_synth.sdf
