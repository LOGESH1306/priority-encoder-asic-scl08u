# Phase 11b: Multi-Corner Post-Route Extracted-SPEF Signoff STA (RUN_FINAL_2X2)
# Purely combinational analysis using valid input-to-output max-delay constraints (no invented clock).
set design_dir "/labroot/OpenLane/designs/project_scl_cp8d/priority_encoder"
set run_dir    "$design_dir/RUN_FINAL_2X2"
set design_name "priority_encoder"
set pdk_base "$::env(PDK_ROOT)/$::env(PDK)"

read_lef "$pdk_base/libs.tech/openlane/digital_cp8d/lef/tech_cp8d.lef"
read_lef "$run_dir/config/core_cp8d_fixed.lef"
read_lef "$run_dir/config/pads_cp8d_fixed.lef"
read_lef "$run_dir/config/corner_cp8d_fixed.lef"

define_corners typ min max
read_liberty -corner typ "$pdk_base/libs.ref/digital_cp8d/lib/cp8d_core_typ.lib"
read_liberty -corner typ "$pdk_base/libs.ref/digital_cp8d/lib/cp8d_pads_typ.lib"
read_liberty -corner min "$pdk_base/libs.ref/digital_cp8d/lib/cp8d_core_min.lib"
read_liberty -corner min "$pdk_base/libs.ref/digital_cp8d/lib/cp8d_pads_min.lib"
read_liberty -corner max "$pdk_base/libs.ref/digital_cp8d/lib/cp8d_core_max.lib"
read_liberty -corner max "$pdk_base/libs.ref/digital_cp8d/lib/cp8d_pads_max.lib"

read_verilog "$run_dir/results/routing/${design_name}_rt_sim.v"
link_design $design_name

read_spef "$run_dir/results/extraction/${design_name}_rt.spef"
read_sdc  "$run_dir/config/io_constraints.sdc"

report_checks -corner typ -path_delay min_max -format full_clock_expanded -endpoint_count 10 > "$run_dir/reports/timing/sta_typ.rpt"
report_checks -corner max -path_delay max -format full_clock_expanded -endpoint_count 10 > "$run_dir/reports/timing/sta_max.rpt"
report_checks -corner min -path_delay min -format full_clock_expanded -endpoint_count 10 > "$run_dir/reports/timing/sta_min.rpt"
report_checks -corner typ -path_delay max -format full_clock_expanded -endpoint_count 10 > "$run_dir/reports/timing/timing_report.txt"

report_wns > "$run_dir/reports/timing/wns.rpt"
report_tns > "$run_dir/reports/timing/tns.rpt"

report_check_types -max_slew -max_capacitance -max_fanout -violators -corner max > "$run_dir/reports/timing/drv_max.rpt"
report_check_types -max_slew -max_capacitance -max_fanout -violators -corner min > "$run_dir/reports/timing/drv_min.rpt"
report_check_types -max_slew -max_capacitance -max_fanout -violators -corner typ > "$run_dir/reports/timing/drv_typ.rpt"

report_power -corner typ > "$run_dir/reports/timing/power_typ.rpt"
report_power -corner max > "$run_dir/reports/timing/power_max.rpt"

write_sdf -corner typ "$run_dir/results/signoff/${design_name}_rt_typ.sdf"
write_sdf -corner max "$run_dir/results/signoff/${design_name}_rt_max.sdf"
write_sdc "$run_dir/results/signoff/${design_name}.sdc"

puts "=== MULTI-CORNER SIGN-OFF STA SUMMARY (COMBINATIONAL) ==="
report_worst_slack -max
report_worst_slack -min
report_wns
report_tns
puts "--- Corner TYP ---"
report_checks -corner typ -path_delay max -format summary
report_checks -corner typ -path_delay min -format summary
puts "--- Corner MAX (Slow) ---"
report_checks -corner max -path_delay max -format summary
puts "--- Corner MIN (Fast) ---"
report_checks -corner min -path_delay max -format summary
report_checks -corner min -path_delay min -format summary
puts "Signoff STA completed successfully."
