# `RUN_FINAL_2X2` RTL-to-GDSII Signoff Report — `priority_encoder` (2 × 2 mm Pad Frame)

**Project**: 4-to-2 Combinational Priority Encoder (`priority_encoder`)  
**Target PDK**: SCL CP8D 0.8 µm CMOS (5.0 V nominal, 2 metal layers: `metal1`, `metal2`)  
**Pad Frame**: Official 2 × 2 mm (`frame2mmx2mm.gds`, `2000.000 × 2000.000 µm`, 16 pads)  
**Silicon Marking**: `OS0403` (`/home/echiphub/Downloads/OS0403.gds`, cell `OS0403_SN`)  
**Run Directory**: `/labroot/OpenLane/designs/project_scl_cp8d/priority_encoder/RUN_FINAL_2X2/`

---

## 1. Summary of 2 × 2 mm Physical Implementation
- **Die Area**: `(0.000, 0.000)` to `(2000.000, 2000.000)` µm (`2000 × 2000 µm`, DBU `0.001 µm`).
- **Core Area**: `(503.100, 507.000)` to `(1497.600, 1470.300)` µm (`19` `N` placement rows; odd `FS` rows removed).
- **2 × 2 mm Pad Frame (`frame2mmx2mm.gds`)**:
  - `7` functional signal pads (`4` `IPAD00` on South, `3` `OTPD02` on North) + `5` spare `ASPAD00` + `2` `PVDD01` (West/East) + `2` `PVSS01` (West/East) + `OS_SCL_logo$1` at `(225.000, 60.000)`.
  - `L11:0` XOR against official `frame2mmx2mm.gds`: **`0.000000 µm²`** (`18/18` pad openings aligned). See [padframe_2x2_mapping.md](../../constraints/padframe_2x2_mapping.md) and [padframe_integration.rpt](padframe_integration.rpt).
- **Detailed Routing & Fillers**: `0` detailed-routing violations, `0` antenna violations, `7,305 µm` total wirelength (`2,311 µm` metal1, `4,993 µm` metal2), `32` signal vias, `252` filler instances (`FILLER1..FILLER6`).
- **Multi-Corner Combinational STA** (`15.00 ns` max delay budget):
  - `MAX` corner: critical path `in[2] -> valid` = `10.26 ns` (slack `+4.74 ns` MET).
  - `TYP` corner: max path = `6.19 ns` (slack `+8.81 ns`); min path `in[2] -> out[0]` = `3.88 ns`.
  - `MIN` corner: max path = `4.48 ns` (slack `+10.52 ns`); min path `in[2] -> out[0]` = `2.58 ns`.
- **Functional & Formal Verification**: `24/24` pre-layout, `3/3` `$equiv` formal equivalence, `24/24` post-synthesis, and `24/24` post-layout SDF timing simulation checks **PASS**.
- **Silicon Marking (`OS0403_SN`)**: Placed at `(895.000, 325.000) -> (1165.000, 385.000)` µm (`R0`, scale `1.0`), `0.000000 µm²` overlap, `0.000000 µm²` pre/post XOR residual across all layers.
- **Final GDS**: `RUN_FINAL_2X2/results/signoff/priority_encoder_FINAL.gds`
  - **SHA256**: `b2f0c3b6c186851e71aa3d2faa070791ee83c601d72a72fc572759339d646d18`
- **DRC (`cp8d_drc.drc`)**: **PASS — 0 violations** across all `71` rule categories.
- **LVS (`lvs_os_scl_cp8d.lvs`)**:
  - **Official untouched-PDK LVS**: Top-level `priority_encoder vs PRIORITY_ENCODER` (`0/0/0/0`), all 6 core stdcells, `OTPD02`, `PVDD01`, `PVSS01` **MATCH**; vendor `IPAD00` fails due to external vendor PDK `L36:0` gap (`1.400 µm` short of `1/0`/`38/0`).
  - **Isolated Diagnostic `L36:0` Respin Copy**: **`INFO : Congratulations! Netlists match.`** (`priority_encoder`, `IPAD00`, `OTPD02`, `PVDD01`, `PVSS01`, `ASPAD00`, and all core cells match).
- **KLayout PNG Screenshots**: All 10 PNGs captured from `RUN_FINAL_2X2/results/signoff/priority_encoder_FINAL.gds` in `RUN_FINAL_2X2/evidence/klayout/`.

---

## 2. Final Stage Status Table (2 × 2 mm)

| Stage | Result |
|---|---|
| Project analysis | PASS |
| RTL validation | PASS |
| Functional simulation | PASS |
| Synthesis | PASS |
| Floorplan | PASS |
| 2 × 2 pad-frame integration | PASS |
| Power planning | PASS |
| Placement | PASS |
| CTS | NOT REQUIRED |
| Global routing | PASS |
| Detailed routing | PASS |
| Parasitic extraction | PASS |
| Timing analysis | PASS |
| Silicon marking | PASS |
| Final GDS | PASS |
| DRC | PASS |
| LVS | FAIL (Vendor PDK `IPAD00` `L36:0` Blocker; Isolated Diag Match) |
| Final screenshots | PASS |
| Foundry approval | PENDING |
