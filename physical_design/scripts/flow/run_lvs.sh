#!/usr/bin/env bash
set -euo pipefail

BASE="/labroot/OpenLane/designs/project_scl_cp8d/priority_encoder/RUN_FINAL_2X2"
PDK_ROOT="/labroot/my_dtech_cp8d/Open_Source_SCL_0.8micron_PDK_digital/open_source_scl_cp8d/open_pdks"
PDK="scl_cp8d"
LVS_DECK="$PDK_ROOT/$PDK/libs.tech/klayout/tech/lvs/lvs_os_scl_cp8d.lvs"
FINAL_GDS="$BASE/results/signoff/priority_encoder_FINAL.gds"
VER_DIR="$BASE/results/verification"

test -f "$FINAL_GDS"
test -f "$LVS_DECK"
test -f "$BASE/results/routing/priority_encoder_rt_pwr.v"

cp -f "$PDK_ROOT/$PDK/libs.ref/digital_cp8d/cdl/core_iolib_cp8d.cdl" "$VER_DIR/core_iolib_cp8d.cdl"

python3 "$BASE/scripts/verilog2spice_clean.py" \
  -spice "$VER_DIR/core_iolib_cp8d.cdl" \
  -verilog "$BASE/results/routing/priority_encoder_rt_pwr.v" \
  -output "$VER_DIR/priority_encoder.cdl" \
  -pos_pwr VDD -neg_pwr GROUND 2>&1 | tee "$BASE/logs/verification/verilog2spice.log"

set +e
(cd "$VER_DIR" && klayout -b -zz \
  -rd input="$FINAL_GDS" \
  -rd top_cell="priority_encoder" \
  -rd schematic1="$VER_DIR/priority_encoder.cdl" \
  -rd target_netlist1="$VER_DIR/priority_encoder_extracted.cir" \
  -rd report="$BASE/reports/lvs/priority_encoder_official.lvsdb" \
  -r "$LVS_DECK") 2>&1 | tee "$BASE/logs/verification/lvs_official.log"
OFFICIAL_RC=${PIPESTATUS[0]}
set -e

klayout -b -zz \
  -rd lvsdb="$BASE/reports/lvs/priority_encoder_official.lvsdb" \
  -rd out_rpt="$BASE/reports/lvs/lvs_official_summary.rpt" \
  -r "$BASE/scripts/parse_lvsdb.py"

echo "Official LVS exit code: $OFFICIAL_RC"

# Also run isolated diagnostic L36:0 respin verification (never modifies FINAL_GDS or original PDK)
DIAG_DIR="$VER_DIR/diag_respin"
DIAG_GDS="$DIAG_DIR/priority_encoder_FINAL_diag_respin.gds"
cp -f "$VER_DIR/core_iolib_cp8d.cdl" "$DIAG_DIR/core_iolib_cp8d.cdl"
cp -f "$VER_DIR/priority_encoder.cdl" "$DIAG_DIR/priority_encoder.cdl"

klayout -b -zz -rd in_gds="$FINAL_GDS" -rd out_gds="$DIAG_GDS" \
  -r "$BASE/scripts/make_diag_chip_gds.py" 2>&1 | tee "$BASE/logs/verification/make_diag_gds.log"

set +e
(cd "$DIAG_DIR" && klayout -b -zz \
  -rd input="$DIAG_GDS" \
  -rd top_cell="priority_encoder" \
  -rd schematic1="$DIAG_DIR/priority_encoder.cdl" \
  -rd target_netlist1="$DIAG_DIR/priority_encoder_diag_extracted.cir" \
  -rd report="$BASE/reports/lvs/priority_encoder_diag.lvsdb" \
  -r "$LVS_DECK") 2>&1 | tee "$BASE/logs/verification/lvs_diag.log"
DIAG_RC=${PIPESTATUS[0]}
set -e

klayout -b -zz \
  -rd lvsdb="$BASE/reports/lvs/priority_encoder_diag.lvsdb" \
  -rd out_rpt="$BASE/reports/lvs/lvs_diag_summary.rpt" \
  -r "$BASE/scripts/parse_lvsdb.py"

echo "Diagnostic LVS exit code: $DIAG_RC"
