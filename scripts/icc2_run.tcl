# IC Compiler II Physical Design Script
set DESIGN_NAME "alu"

# Create library
create_lib -technology /tools/synopsys/libs/tsmc28/tech/tsmc28.tf \
           -ref_libs {/tools/synopsys/libs/tsmc28/ndm/stdcells} alu_lib

# Read synthesized netlist and constraints
read_verilog ../netlist/alu_synth.v
read_sdc ../netlist/alu_synth.sdc

# Floorplanning
initialize_floorplan -core_utilization 0.7 -core_offset 5.0

# Power Planning
create_power_plan -ring_width 2 -ring_spacing 1 -mesh_width 1 -mesh_spacing 5
synthesize_power_plan

# Placement
place_opt

# Clock Tree Synthesis
clock_opt

# Routing
route_auto
route_opt

# Signoff and export
report_timing > ../reports/timing_report_icc2.txt
report_design > ../reports/area_report_icc2.txt
write_gds ../gds/alu.gds
write_verilog ../netlist/alu_routed.v
write_sdf ../netlist/alu_routed.sdf
