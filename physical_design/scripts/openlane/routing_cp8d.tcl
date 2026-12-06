# Phase 10: Global Routing, Detailed Routing, Antenna Verification & Fillers (RUN_FINAL_2X2)
set design_dir "/labroot/OpenLane/designs/project_scl_cp8d/priority_encoder"
set run_dir    "$design_dir/RUN_FINAL_2X2"
set design_name "priority_encoder"
set pdk_base "$::env(PDK_ROOT)/$::env(PDK)"

set_thread_count 4

read_lef "$pdk_base/libs.tech/openlane/digital_cp8d/lef/tech_cp8d.lef"
read_lef "$run_dir/config/core_cp8d_fixed.lef"
read_lef "$run_dir/config/pads_cp8d_fixed.lef"
read_lef "$run_dir/config/corner_cp8d_fixed.lef"

read_def "$run_dir/results/placement/${design_name}_pl.def"

set_global_routing_layer_adjustment metal1 0.20
set_global_routing_layer_adjustment metal2 0.20
set_routing_layers -signal metal1-metal2 -clock metal1-metal2

puts "=== GLOBAL ROUTING ==="
global_route -allow_congestion \
    -congestion_report_file "$run_dir/reports/routing/congestion.rpt" \
    -verbose

write_def "$run_dir/results/routing/${design_name}_grt.def"

puts "=== DETAILED ROUTING ==="
detailed_route \
    -output_drc "$run_dir/reports/routing/drc.rpt" \
    -droute_end_iter 64 \
    -verbose 1

puts "=== ANTENNA VERIFICATION ==="
set ant_count [check_antennas -verbose]
puts "Antenna violations count: $ant_count"

filler_placement {FILLER1 FILLER2 FILLER3 FILLER4 FILLER5 FILLER6}
add_global_connection -net VDD -pin_pattern VDD -power
add_global_connection -net GROUND -pin_pattern GROUND -ground
global_connect

write_def "$run_dir/results/routing/${design_name}_rt.def"
write_db  "$run_dir/results/routing/${design_name}_rt.odb"
write_verilog -include_pwr_gnd -remove_cells {CORNER} "$run_dir/results/routing/${design_name}_rt_pwr.v"
write_verilog -remove_cells {FILLER1 FILLER2 FILLER3 FILLER4 FILLER5 FILLER6 CORNER PVDD01 PVSS01 ASPAD00} "$run_dir/results/routing/${design_name}_rt_sim.v"
puts "Routing & Antenna completed successfully."
