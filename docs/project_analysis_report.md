# Phase 1 – Complete Project Analysis Report: Priority Encoder ASIC (`priority_encoder`)

**Original Source Directory:** `/labroot/OpenLane/designs/project_scl_cp8d/priority_encoder/RUN_FINAL_2X2`  
**Target Technology:** Semi-Conductor Laboratory (SCL) `0.8 µm` CMOS (`open_source_scl_cp8d`, `5.0 V` nominal)  
**Silicon / Tape-Out ID:** `OS0403` (`OS0403_priority_encoder_04122026_v0.gds`)

---

## 1. Extracted RTL Architecture & Specifications

| Parameter | Extracted Value (from `priority_encoder_core.v` & `priority_encoder_io.v`) |
|---|---|
| **Top Module** | `priority_encoder` (`priority_encoder_io.v` wrapping `priority_encoder_core`) |
| **Core Submodule** | `priority_encoder_core` |
| **Input Bits** | `4` (`input wire [3:0] in`) |
| **Output Bits** | `3` (`output wire [1:0] out`, `output wire valid`) |
| **Priority Order** | Active-high MSB-first: `in[3] > in[2] > in[1] > in[0]` |
| **Priority Encoding Mechanism** | Combinational `if / else if` priority tree (`priority_encoder_core.v`) mapped to `INVR00`, `OR2100`, `OR3100`, `ORND00` |
| **Valid Output Signal** | `valid` (`1'b1` when `|in` is true; `1'b0` when `in == 4'b0000`) |
| **Clock & Reset** | **None** (`0` flip-flops, `0` latches; `CLOCK_TREE_SYNTH: false`, `RUN_CTS: false`) |
| **Architecture Type** | **100% Combinational, Clockless & Reset-Free** |
| **Supported Operating Conditions** | Multi-corner SCL CP8D `0.8 µm` CMOS (`typ`, `min`, `max` Liberty corners; `5.0 V` nominal; `15.00 ns` max combinational pad-to-pad delay budget, `0.50 ns` input transition, `5.0 pF` output load, `0.95`/`1.05` OCV derate) |

---

## 2. Verification & Physical Design Evidence

- **Lint & Functional Simulation (`Verilator 5.050`, `Icarus Verilog`, `Yosys 0.9`)**:
  - `verilator_lint_core.log`: clean elaboration (`0` warnings/errors).
  - Pre-layout RTL (`sim_pre_run.log`): `24 / 24` checks **PASS** (`0` errors).
  - Formal synthesis equivalence (`formal_equiv_synth.log`): `3 / 3` `$equiv` outputs proved equivalent (`out[0]`, `out[1]`, `valid`).
  - Post-synthesis gate-level (`sim_syn_run.log`): `24 / 24` checks **PASS** (`0` errors).
  - Post-layout SDF timing (`sim_post_run.log` with `priority_encoder_rt_typ.sdf`): `24 / 24` checks **PASS** (`0` errors).
- **Synthesis (`Yosys 0.9`)**: `18` cells (`5` combinational core logic gates + `6` output driver buffers `INVR02`/`INVR05` + `4× IPAD00` + `3× OTPD02`), `1,216.020` PDK area units, `0` check errors.
- **Floorplan & `2×2 mm` Official Padframe (`OpenROAD` + `KLayout`)**: `2000 × 2000 µm` die (`frame2mmx2mm.gds`), snapped core `503.10 × 507.00 → 1497.60 × 1495.65 µm` (`983,212.425 µm²`, `20` `N` rows kept after `19` odd `FS` rows removed), `L11:0` XOR `0.000000 µm²` (`18/18` pad openings aligned).
- **Placement & Routing (`OpenROAD`)**: `0.889%` movable utilization (`4,481.772 µm²`), `0` legalizer displacement, `7,305 µm` routed wirelength (`2,311 µm` M1, `4,993 µm` M2), `32` signal vias, `0` detailed-routing DRC errors, `0` antenna violations, `252` `FILLER1..6` instances.
- **OpenRCX & Multi-Corner STA (`OpenSTA`)**: `22` nets extracted (`40` rsegs, `40` caps, `44` ccs). Against `15.00 ns` `set_max_delay`: `MAX` corner critical path `in[2] → valid` = `10.26 ns` (slack **`+4.74 ns`**); `TYP` max = `6.19 ns` (slack **`+8.81 ns`**), min = `3.88 ns`; `MIN` max = `4.48 ns` (slack **`+10.52 ns`**), min = `2.58 ns`; `WNS = 0.00`, `TNS = 0.00`.
- **DRC & LVS (`KLayout`)**:
  - `cp8d_drc.drc` (`final_drc.lyrdb` / `drc_summary.txt`): **`0` violations** across `71` checked rule categories.
  - Official untouched-PDK LVS (`lvs_official_summary.rpt`): Top-level `priority_encoder` vs `PRIORITY_ENCODER` **`Match`** (`0/0/0/0`), all `6` stdcells + `OTPD02`/`PVDD01`/`PVSS01` **`Match`**, vendor `IPAD00` fails due to external PDK `L36:0` gap (`1.400 µm`). Isolated diagnostic respin (`lvs_diag_summary.rpt`) matches `IPAD00` cleanly (`11/12` match, `ASPAD00` spare pin unrouted by design).
- **Final GDSII (`OS0403_priority_encoder_04122026_v0.gds`)**: `225,088` bytes, MD5 `862e4670e7c2ec937648367d7cd4f757`, SHA256 `b2f0c3b6c186851e71aa3d2faa070791ee83c601d72a72fc572759339d646d18`, `OS0403_SN` verified at `(895.000, 325.000) → (1165.000, 385.000) µm`.
