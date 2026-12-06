# Phase 8b: OpenROAD Detailed Placement, Legalization & Timing Check/Repair (RUN_FINAL_2X2)
set design_dir "/labroot/OpenLane/designs/project_scl_cp8d/priority_encoder"
set run_dir    "$design_dir/RUN_FINAL_2X2"
set design_name "priority_encoder"
set pdk_base "$::env(PDK_ROOT)/$::env(PDK)"

set_thread_count 4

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

read_def "$run_dir/results/placement/${design_name}_gpl.def"
read_sdc "$run_dir/config/io_constraints.sdc"

set_dont_use [get_lib_cells */INVR01]
set_cmd_units -time ns -capacitance pF -resistance kOhm -voltage V -current mA
set_wire_rc -signal -resistance 4.12e-5 -capacitance 4.59e-5

set_placement_padding -global -left 1 -right 1
detailed_placement
check_placement -verbose

estimate_parasitics -placement
puts "=== Pre-Repair Placement Timing ==="
report_worst_slack -max
report_worst_slack -min

repair_timing -setup -verbose

set_placement_padding -global -left 1 -right 1
detailed_placement
check_placement -verbose

estimate_parasitics -placement
report_wns > "$run_dir/reports/placement/wns.rpt"
report_tns > "$run_dir/reports/placement/tns.rpt"
report_checks -corner max -path_delay max -format full_clock_expanded > "$run_dir/reports/placement/timing_max.rpt"
report_design_area > "$run_dir/reports/placement/design_area.rpt"
puts "=== Post-Repair Placement Timing ==="
report_worst_slack -max
report_worst_slack -min

write_def "$run_dir/results/placement/${design_name}_pl.def"
write_db  "$run_dir/results/placement/${design_name}_pl.odb"
puts "Detailed placement & legalization completed successfully."
