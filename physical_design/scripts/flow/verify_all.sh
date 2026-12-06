#!/usr/bin/env bash
set -euo pipefail

BASE="/labroot/OpenLane/designs/project_scl_cp8d/priority_encoder/RUN_FINAL_2X2"
ERRORS=0

check_nonempty() {
    if [[ ! -s "$1" ]]; then
        echo "MISSING OR EMPTY: $1"
        ERRORS=$((ERRORS + 1))
    else
        echo "OK: $1"
    fi
}

echo "=== Verifying Required Artifacts & Reports in RUN_FINAL_2X2 ==="
check_nonempty "$BASE/src/priority_encoder_core.v"
check_nonempty "$BASE/src/priority_encoder_io.v"
check_nonempty "$BASE/src/tb_priority_encoder.v"
check_nonempty "$BASE/results/synthesis/priority_encoder_sys.v"
check_nonempty "$BASE/results/floorplan/priority_encoder_pdn.def"
check_nonempty "$BASE/results/placement/priority_encoder_pl.def"
check_nonempty "$BASE/results/routing/priority_encoder_rt.def"
check_nonempty "$BASE/results/extraction/priority_encoder_rt.spef"
check_nonempty "$BASE/results/signoff/priority_encoder_rt_typ.sdf"
check_nonempty "$BASE/results/signoff/priority_encoder_FINAL.gds"
check_nonempty "$BASE/results/signoff/priority_encoder_FINAL.gds.sha256"
check_nonempty "$BASE/reports/drc/final_drc.lyrdb"
check_nonempty "$BASE/reports/drc/drc_summary.txt"
check_nonempty "$BASE/reports/lvs/priority_encoder_official.lvsdb"
check_nonempty "$BASE/reports/lvs/lvs_official_summary.rpt"
check_nonempty "$BASE/reports/final/SILICON_MARKING_REPORT.md"
check_nonempty "$BASE/reports/final/gds_hierarchy.rpt"
check_nonempty "$BASE/reports/final/padframe_integration.rpt"

for png in \
  01_complete_chip.png \
  02_complete_2x2_padframe.png \
  03_core_placement.png \
  04_power_ground_network.png \
  05_routed_layout.png \
  06_silicon_number_OS0403.png \
  07_layer_view.png \
  08_final_drc_view.png \
  09_padframe_detail.png \
  10_final_chip_detail.png
do
    check_nonempty "$BASE/evidence/klayout/$png"
done

echo "=== Checking Functional & Physical Verification Pass Criteria ==="
grep -q "STATUS: ALL FUNCTIONAL CHECKS PASSED" "$BASE/logs/verification/sim_pre_run.log" || { echo "FAIL: Pre-layout sim"; ERRORS=$((ERRORS + 1)); }
grep -q "STATUS: ALL FUNCTIONAL CHECKS PASSED" "$BASE/logs/verification/sim_syn_run.log" || { echo "FAIL: Post-synth sim"; ERRORS=$((ERRORS + 1)); }
grep -q "STATUS: ALL FUNCTIONAL CHECKS PASSED" "$BASE/logs/verification/sim_post_run.log" || { echo "FAIL: Post-layout SDF sim"; ERRORS=$((ERRORS + 1)); }
grep -q "Equivalence successfully proven!" "$BASE/logs/verification/formal_equiv_synth.log" || { echo "FAIL: Formal equiv"; ERRORS=$((ERRORS + 1)); }
grep -q "Alignment Status : PASS" "$BASE/reports/final/padframe_integration.rpt" || { echo "FAIL: Padframe XOR"; ERRORS=$((ERRORS + 1)); }
grep -q "DRC Status               : PASS (0 violations)" "$BASE/reports/drc/drc_summary.txt" || { echo "FAIL: DRC not clean"; ERRORS=$((ERRORS + 1)); }

if [[ $ERRORS -gt 0 ]]; then
    echo "VERIFY_ALL: FAILED ($ERRORS issue(s))"
    exit 1
fi
echo "VERIFY_ALL: ALL CHECKED ARTIFACTS AND GATES PASSED (see lvs_official_summary.rpt for official LVS status)."
