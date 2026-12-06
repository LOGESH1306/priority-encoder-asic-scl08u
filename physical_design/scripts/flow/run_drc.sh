#!/usr/bin/env bash
set -euo pipefail

BASE="/labroot/OpenLane/designs/project_scl_cp8d/priority_encoder/RUN_FINAL_2X2"
PDK_ROOT="/labroot/my_dtech_cp8d/Open_Source_SCL_0.8micron_PDK_digital/open_source_scl_cp8d/open_pdks"
PDK="scl_cp8d"
DRC_DECK="$PDK_ROOT/$PDK/libs.tech/klayout/tech/drc/cp8d_drc.drc"
FINAL_GDS="$BASE/results/signoff/priority_encoder_FINAL.gds"
DRC_RPT="$BASE/reports/drc/final_drc.lyrdb"

test -f "$FINAL_GDS"
test -f "$DRC_DECK"

klayout -b -zz \
  -rd input="$FINAL_GDS" \
  -rd top_cell="priority_encoder" \
  -rd report1="$DRC_RPT" \
  -r "$DRC_DECK" 2>&1 | tee "$BASE/logs/verification/drc.log"

python3 "$BASE/scripts/parse_drc.py" "$DRC_RPT" "$BASE/reports/drc/drc_summary.txt"
