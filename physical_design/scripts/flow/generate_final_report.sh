#!/usr/bin/env bash
set -euo pipefail

BASE="/labroot/OpenLane/designs/project_scl_cp8d/priority_encoder/RUN_FINAL_2X2"

# Generate FILE_INVENTORY.md recursively from actual RUN_FINAL_2X2 contents
{
  echo "# RUN_FINAL_2X2 File Inventory"
  echo ""
  echo "Generated automatically from \`$BASE\`."
  echo ""
  echo "| Relative Path | Size (bytes) | Purpose | Status |"
  echo "|---|---|---|---|"
  (cd "$BASE" && find . -type f | sort) | while read -r rel; do
    clean="${rel#./}"
    sz=$(stat -c %s "$BASE/$clean")
    case "$clean" in
      src/*.v) purpose="Verilog RTL / testbench source" ;;
      src/*.txt) purpose="Golden functional reference vectors" ;;
      config/*.lef|config/*.lib|config/cp8d_yosys_cells.v) purpose="Isolated PDK technology/library config" ;;
      config/frame3mmx3mm.*) purpose="Official 3x3 mm pad-frame reference copy" ;;
      config/*) purpose="Project/padframe/SDC/environment configuration" ;;
      scripts/*.sh|scripts/*.tcl|scripts/*.ys|scripts/*.py) purpose="Flow / verification / reporting script" ;;
      logs/*) purpose="Stage execution log" ;;
      reports/drc/*) purpose="DRC database & parsed summary" ;;
      reports/lvs/*) purpose="LVS database & parsed summary" ;;
      reports/timing/*) purpose="Multi-corner STA timing/power/DRV report" ;;
      reports/final/*) purpose="Signoff / hierarchy / marking / inventory report" ;;
      reports/*) purpose="Stage report" ;;
      results/signoff/*FINAL.gds*) purpose="Final signoff GDSII / SHA256" ;;
      results/*) purpose="Stage intermediate / signoff deliverable" ;;
      evidence/klayout/*.png) purpose="Original KLayout PNG screenshot from FINAL GDS" ;;
      evidence/*) purpose="Verification evidence" ;;
      *) purpose="RUN_FINAL_2X2 artifact" ;;
    esac
    st=$(if [[ "$sz" -gt 0 ]]; then echo "PRESENT"; else echo "EMPTY"; fi)
    echo "| \`$clean\` | $sz | $purpose | $st |"
  done
} > "$BASE/reports/final/FILE_INVENTORY.md"

echo "Generated $BASE/reports/final/FILE_INVENTORY.md"
