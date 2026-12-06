#!/usr/bin/env bash
set -euo pipefail

DESIGN_DIR="/labroot/OpenLane/designs/project_scl_cp8d/priority_encoder"
BASE="$DESIGN_DIR/RUN_FINAL_2X2"
export PDK_ROOT="/labroot/my_dtech_cp8d/Open_Source_SCL_0.8micron_PDK_digital/open_source_scl_cp8d/open_pdks"
export PDK="scl_cp8d"

CP8D_V="$PDK_ROOT/$PDK/libs.ref/digital_cp8d/verilog/cp8d.v"
LIB_DIR="$PDK_ROOT/$PDK/libs.ref/digital_cp8d/lib"
LEF_TECH="$PDK_ROOT/$PDK/libs.tech/openlane/digital_cp8d/lef/tech_cp8d.lef"
GDS_DIR="$PDK_ROOT/$PDK/libs.ref/digital_cp8d/gds"
KLAYOUT_TECH="$PDK_ROOT/$PDK/libs.tech/klayout/tech"
OPENLANE_IMG="ghcr.io/the-openroad-project/openlane:ff5509f65b17bfa4068d5336495ab1718987ff69-amd64"

echo "=== 0. Pre-flight Tool & Input Checks ==="
for tool in verilator iverilog vvp yosys openroad klayout docker python3 sha256sum; do
    command -v "$tool" >/dev/null || { echo "ERROR: Missing required tool '$tool'"; exit 1; }
done
for f in \
  "$BASE/src/priority_encoder_core.v" \
  "$BASE/src/priority_encoder_io.v" \
  "$BASE/src/tb_priority_encoder.v" \
  "$BASE/config/io_constraints.sdc" \
  "$BASE/config/frame2mmx2mm.gds" \
  "/home/echiphub/Downloads/OS0403.gds"
do
    test -s "$f" || { echo "ERROR: Missing input file '$f'"; exit 1; }
done

cd "$DESIGN_DIR"

# 1. RTL Validation & Pre-Layout Simulation
bash "$BASE/scripts/rtl_validate_and_sim.sh"

# 2. Synthesis, Formal Equivalence & Post-Synth Gate-Level Simulation
yosys -c "$BASE/scripts/yosys_synth.tcl" > "$BASE/logs/synthesis/yosys_synth.log" 2>&1
test -s "$BASE/results/synthesis/priority_encoder_sys.v"
yosys -l "$BASE/logs/verification/formal_equiv_synth.log" "$BASE/scripts/equiv_synth.ys"
iverilog -Wall -Dfunctional -DVCD_FILE=\"$BASE/results/verification/tb_synth.vcd\" \
  -o "$BASE/results/verification/tb_synth.vvp" \
  "$CP8D_V" "$BASE/results/synthesis/priority_encoder_sys.v" "$BASE/src/tb_priority_encoder.v"
vvp "$BASE/results/verification/tb_synth.vvp" | tee "$BASE/logs/verification/sim_syn_run.log"
grep -q "STATUS: ALL FUNCTIONAL CHECKS PASSED" "$BASE/logs/verification/sim_syn_run.log"

# 3. Floorplan, PDN & Placement
openroad -exit -no_init -no_splash "$BASE/scripts/floorplan_cp8d.tcl" 2>&1 | tee "$BASE/logs/floorplan/floorplan.log"
openroad -exit -no_init -no_splash "$BASE/scripts/pdn_cp8d.tcl" 2>&1 | tee "$BASE/logs/floorplan/pdn.log"
openroad -exit -no_init -no_splash "$BASE/scripts/global_placement.tcl" 2>&1 | tee "$BASE/logs/placement/global_placement.log"
openroad -exit -no_init -no_splash "$BASE/scripts/detailed_placement.tcl" 2>&1 | tee "$BASE/logs/placement/detailed_placement.log"

# 4. CTS Decision (Purely Combinational — NOT REQUIRED)
cat << 'CTSEOF' > "$BASE/reports/cts/cts_decision.md"
# Clock Tree Synthesis (CTS) Decision

- **Design**: `priority_encoder` (`priority_encoder_core`)
- **Clock Ports**: None
- **Sequential Elements (Flip-Flops / Latches)**: 0
- **Decision**: **CTS NOT REQUIRED** — The design is a purely combinational 4-to-2 priority encoder. No synthetic clock or forced CTS was introduced.
CTSEOF
echo "CTS NOT REQUIRED: purely combinational design (0 sequential elements)." | tee "$BASE/logs/cts/cts.log"

# 5. Routing, OpenRCX & Multi-Corner Combinational STA (OpenLane Docker OpenROAD)
docker run --rm --user "$(id -u):$(id -g)" \
  -v /labroot/OpenLane:/labroot/OpenLane \
  -v /labroot/my_dtech_cp8d:/labroot/my_dtech_cp8d \
  -e PDK_ROOT="$PDK_ROOT" -e PDK="$PDK" "$OPENLANE_IMG" sh -c "
    cd $DESIGN_DIR && \
    openroad -exit -no_init -no_splash RUN_FINAL_2X2/scripts/routing_cp8d.tcl > RUN_FINAL_2X2/logs/routing/routing_docker.log 2>&1 && \
    openroad -exit -no_init -no_splash RUN_FINAL_2X2/scripts/rcx_cp8d.tcl > RUN_FINAL_2X2/logs/extraction/rcx.log 2>&1 && \
    openroad -exit -no_init -no_splash RUN_FINAL_2X2/scripts/run_sta.tcl > RUN_FINAL_2X2/logs/verification/sta.log 2>&1"

# 6. Post-Layout SDF Timing Simulation
iverilog -Wall -gspecify -Ttyp -DPOST_LAYOUT_SDF \
  -DSDF_FILE=\"$BASE/results/signoff/priority_encoder_rt_typ.sdf\" \
  -DVCD_FILE=\"$BASE/results/verification/tb_postlayout.vcd\" \
  -o "$BASE/results/verification/tb_postlayout.vvp" \
  "$CP8D_V" "$BASE/results/routing/priority_encoder_rt_sim.v" "$BASE/src/tb_priority_encoder.v"
vvp "$BASE/results/verification/tb_postlayout.vvp" | tee "$BASE/logs/verification/sim_post_run.log"
grep -q "STATUS: ALL FUNCTIONAL CHECKS PASSED" "$BASE/logs/verification/sim_post_run.log"

# 7. DEF->GDS, Metal2 Repair, Frame3x3 Merge, OS0403 Integration & Verification
klayout -b -zz -rd in_def="$BASE/results/routing/priority_encoder_rt.def" \
  -rd out_gds="$BASE/results/signoff/priority_encoder_raw.gds" \
  -rd tech_lef="$LEF_TECH" \
  -rd cell_lefs="$BASE/config/core_cp8d_fixed.lef,$BASE/config/corner_cp8d_fixed.lef,$BASE/config/pads_cp8d_fixed.lef" \
  -rd in_gds="$GDS_DIR/std_cells_cp8d.gds,$GDS_DIR/pads_cp8d.gds,$GDS_DIR/CORNER.gds" \
  -rd layer_map="$KLAYOUT_TECH/scl_cp8d.map" -r "$BASE/scripts/def2gds.py" \
  2>&1 | tee "$BASE/logs/verification/def2gds.log"

klayout -b -zz -rd in_gds="$BASE/results/signoff/priority_encoder_raw.gds" \
  -rd out_gds="$BASE/results/signoff/priority_encoder_repaired.gds" \
  -r "$BASE/scripts/repair_m2_width.py" 2>&1 | tee "$BASE/logs/verification/repair_m2.log"

klayout -b -zz -rd in_gds="$BASE/results/signoff/priority_encoder_repaired.gds" \
  -rd frame_gds="$BASE/config/frame2mmx2mm.gds" \
  -rd out_gds="$BASE/results/signoff/priority_encoder_padframe.gds" \
  -r "$BASE/scripts/merge_frame2.py" 2>&1 | tee "$BASE/logs/verification/merge_frame2.log"

klayout -b -zz -rd in_gds="$BASE/results/signoff/priority_encoder_padframe.gds" \
  -rd id_gds="/home/echiphub/Downloads/OS0403.gds" \
  -rd out_gds="$BASE/results/signoff/priority_encoder_FINAL.gds" \
  -rd rpt="$BASE/reports/final/os0403_integration.rpt" \
  -rd md_rpt="$BASE/reports/final/SILICON_MARKING_REPORT.md" \
  -r "$BASE/scripts/integrate_os0403.py" 2>&1 | tee "$BASE/logs/verification/integrate_os0403.log"

klayout -b -zz -rd gds="$BASE/results/signoff/priority_encoder_FINAL.gds" \
  -rd frame_gds="$BASE/config/frame2mmx2mm.gds" -rd rpt_dir="$BASE/reports/final" \
  -r "$BASE/scripts/verify_gds_and_padframe.py" 2>&1 | tee "$BASE/logs/verification/verify_gds.log"

sha256sum "$BASE/results/signoff/priority_encoder_FINAL.gds" | tee "$BASE/results/signoff/priority_encoder_FINAL.gds.sha256"

# 8. DRC & LVS Signoff
bash "$BASE/scripts/run_drc.sh"
bash "$BASE/scripts/run_lvs.sh"

# 9. KLayout PNG Screenshots
DISPLAY=${DISPLAY:-:0} klayout -e \
  -rd gds="$BASE/results/signoff/priority_encoder_FINAL.gds" \
  -rd out_dir="$BASE/evidence/klayout" \
  -rd lyp="$KLAYOUT_TECH/scl_cp8d.lyp" \
  -rd drc="$BASE/reports/drc/final_drc.lyrdb" \
  -r "$BASE/scripts/capture_klayout_screenshots.py" 2>&1 | tee "$BASE/logs/verification/screenshots.log"

# 10. Verify & Inventory
bash "$BASE/scripts/generate_final_report.sh"
bash "$BASE/scripts/verify_all.sh"
