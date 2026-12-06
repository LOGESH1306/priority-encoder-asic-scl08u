#!/usr/bin/env bash
set -euo pipefail

DESIGN_DIR="/labroot/OpenLane/designs/project_scl_cp8d/priority_encoder"
BASE="$DESIGN_DIR/RUN_FINAL_2X2"
export PDK_ROOT="/labroot/my_dtech_cp8d/Open_Source_SCL_0.8micron_PDK_digital/open_source_scl_cp8d/open_pdks"
export PDK="scl_cp8d"
CP8D_V="$PDK_ROOT/$PDK/libs.ref/digital_cp8d/verilog/cp8d.v"
LIB_DIR="$PDK_ROOT/$PDK/libs.ref/digital_cp8d/lib"

echo "=== 1. Verilator Strict Lint (Core RTL) ==="
verilator --lint-only -Wall --top-module priority_encoder_core \
  "$BASE/src/priority_encoder_core.v" 2>&1 | tee "$BASE/logs/verification/verilator_lint_core.log"

echo "=== 2. Icarus Verilog Strict Compile Check ==="
iverilog -Wall -g2005 -tnull \
  "$CP8D_V" "$BASE/src/priority_encoder_core.v" "$BASE/src/priority_encoder_io.v" \
  2>&1 | tee "$BASE/logs/verification/iverilog_lint.log"

echo "=== 3. Yosys RTL Elaboration, Hierarchy, Latch & Driver Check ==="
yosys -l "$BASE/logs/synthesis/rtl_yosys_elab.log" -p "
  read_liberty -lib $LIB_DIR/cp8d_core_typ.lib;
  read_liberty -lib $LIB_DIR/cp8d_pads_typ.lib;
  read_verilog $BASE/src/priority_encoder_core.v $BASE/src/priority_encoder_io.v;
  hierarchy -check -top priority_encoder;
  proc;
  flatten;
  opt;
  check -assert
"

echo "=== 4. Pre-Layout Exhaustive Self-Checking Simulation ==="
iverilog -Wall -Dfunctional \
  -DVCD_FILE=\"$BASE/results/verification/tb_prelayout.vcd\" \
  -o "$BASE/results/verification/tb_prelayout.vvp" \
  "$CP8D_V" "$BASE/src/priority_encoder_core.v" "$BASE/src/priority_encoder_io.v" "$BASE/src/tb_priority_encoder.v"
vvp "$BASE/results/verification/tb_prelayout.vvp" | tee "$BASE/logs/verification/sim_pre_run.log"
grep -q "STATUS: ALL FUNCTIONAL CHECKS PASSED" "$BASE/logs/verification/sim_pre_run.log"
echo "RTL Validation & Pre-Layout Simulation PASSED."
