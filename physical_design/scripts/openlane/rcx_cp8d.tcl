# Phase 11a: OpenROAD Parasitic Extraction (OpenRCX) (RUN_FINAL_2X2)
set design_dir "/labroot/OpenLane/designs/project_scl_cp8d/priority_encoder"
set run_dir    "$design_dir/RUN_FINAL_2X2"
set design_name "priority_encoder"
set pdk_base "$::env(PDK_ROOT)/$::env(PDK)"

read_lef "$pdk_base/libs.tech/openlane/digital_cp8d/lef/tech_cp8d.lef"
read_lef "$run_dir/config/core_cp8d_fixed.lef"
read_lef "$run_dir/config/pads_cp8d_fixed.lef"
read_lef "$run_dir/config/corner_cp8d_fixed.lef"

read_def "$run_dir/results/routing/${design_name}_rt.def"

define_process_corner -ext_model_index 0 "$pdk_base/libs.tech/openrcx/scl800.rcx.lib"
extract_parasitics -ext_model_file "$pdk_base/libs.tech/openrcx/scl800.rcx.lib"

write_spef "$run_dir/results/extraction/${design_name}_rt.spef"
puts "Parasitic extraction completed successfully."
