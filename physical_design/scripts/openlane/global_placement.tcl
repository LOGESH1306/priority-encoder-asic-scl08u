# Phase 8a: OpenROAD Global Placement (RUN_FINAL_2X2)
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

read_def "$run_dir/results/floorplan/${design_name}_pdn.def"
read_sdc "$run_dir/config/io_constraints.sdc"

set_dont_use [get_lib_cells */INVR01]
set_cmd_units -time ns -capacitance pF -resistance kOhm -voltage V -current mA
set_wire_rc -signal -resistance 4.12e-5 -capacitance 4.59e-5

set_placement_padding -global -left 1 -right 1
global_placement -density 0.45 -routability_driven

write_def "$run_dir/results/placement/${design_name}_gpl.def"
write_db  "$run_dir/results/placement/${design_name}_gpl.odb"
puts "Global placement completed successfully."
