# Phase 6: OpenROAD Floorplan & Official frame3mmx3mm IO Pad Ring (RUN_FINAL_2X2)
set design_dir "/labroot/OpenLane/designs/project_scl_cp8d/priority_encoder"
set run_dir    "$design_dir/RUN_FINAL_2X2"
set design_name "priority_encoder"
set pdk_base "$::env(PDK_ROOT)/$::env(PDK)"

read_liberty "$pdk_base/libs.ref/digital_cp8d/lib/cp8d_core_typ.lib"
read_liberty "$pdk_base/libs.ref/digital_cp8d/lib/cp8d_pads_typ.lib"

read_lef "$pdk_base/libs.tech/openlane/digital_cp8d/lef/tech_cp8d.lef"
read_lef "$run_dir/config/core_cp8d_fixed.lef"
read_lef "$run_dir/config/pads_cp8d_fixed.lef"
read_lef "$run_dir/config/corner_cp8d_fixed.lef"

read_verilog "$run_dir/results/synthesis/${design_name}_sys.v"
link_design $design_name

read_sdc "$run_dir/config/io_constraints.sdc"

# 2mm x 2mm Die with 1mm x 1mm Core Area (matching config.json & frame2mmx2mm)
initialize_floorplan -site CORE \
    -die_area "0 0 2000 2000" \
    -core_area "500 500 1500 1500"

# Remove odd-numbered (FS) rows to avoid foundry DRC 2.1.1 / 2.2.1 well-abutment errors
set rows [[ord::get_db_block] getRows]
set count 0
set removed 0
foreach row $rows {
    if {[expr {$count % 2}] != 0} {
        odb::dbRow_destroy $row
        incr removed
    }
    incr count
}
puts "Custom Row Modification: Removed $removed odd (FS) rows; kept [expr {$count - $removed}] N rows."

make_tracks metal1 -x_offset 0 -x_pitch 3.7 -y_offset 0 -y_pitch 3.7
make_tracks metal2 -x_offset 1.95 -x_pitch 3.9 -y_offset 0 -y_pitch 3.9

source "$run_dir/scripts/pdn_order_padframe_2x2.tcl"

write_def "$run_dir/results/floorplan/${design_name}.def"
write_def "$run_dir/results/floorplan/${design_name}_io.def"
write_db  "$run_dir/results/floorplan/${design_name}.odb"
write_sdc "$run_dir/results/floorplan/${design_name}.sdc"

set block [ord::get_db_block]
set die [$block getDieArea]
set core [$block getCoreArea]
puts "DIE_AREA_DBU: [$die xMin] [$die yMin] [$die xMax] [$die yMax]"
puts "CORE_AREA_DBU: [$core xMin] [$core yMin] [$core xMax] [$core yMax]"
puts "ROWS_KEPT: [llength [$block getRows]]"
puts "BTERMS: [llength [$block getBTerms]]"
puts "INSTS: [llength [$block getInsts]]"
puts "Floorplan completed successfully."
