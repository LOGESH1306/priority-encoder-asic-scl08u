# Area & Cell Distribution Summary

Extracted from [`1-synthesis.stat.rpt`](../synthesis/1-synthesis.stat.rpt), [`floorplan.log`](../../physical_design/floorplan/floorplan.log), [`global_placement.log`](../../physical_design/placement/global_placement.log), [`detailed_placement.log`](../../physical_design/placement/detailed_placement.log), [`routing_docker.log`](../../physical_design/routing/routing_docker.log), and [`gds_hierarchy.rpt`](../../physical_design/signoff/gds_hierarchy.rpt).

| Metric | Value | Source |
|---|---|---|
| **Die Area** | `2000.0 × 2000.0 µm` (`4.00 mm²`) | `config.json`, `floorplan.log` |
| **Core Area (Target)** | `500, 500 → 1500, 1500 µm` (`1000 × 1000 µm` = `1.00 mm²`) | `config.json` |
| **Core Area (Snapped Site Grid)** | `503.10, 507.00 → 1497.60, 1495.65 µm` (`983,212.425 µm²`, `20` `N` rows kept after `19` odd `FS` rows removed) | `floorplan.log`, `global_placement.log` |
| **Synthesized Module Area (`yosys stat`)** | `1,216.020` PDK area units (`18` synthesized cells) | `1-synthesis.stat.rpt` |
| **Movable Standard Cell Area (`GPL`)** | `4,481.772 µm²` (`4,449 µm²` in DPL; `0.889%` utilization) | `global_placement.log`, `detailed_placement.log` |
| **Fixed Padframe Instances Area (`GPL`)** | `479,000.925 µm²` | `global_placement.log` |
| **Routed Wirelength & Vias** | `7,305 µm` (`2,311 µm` M1 + `4,993 µm` M2), `32` signal vias | `routing_docker.log` |
| **Filler Instances** | `252` (`136× FILLER1`, `23× FILLER2`, `20× FILLER3`, `26× FILLER4`, `24× FILLER5`, `23× FILLER6`) | `gds_hierarchy.rpt` |
| **Total Top-Level GDS Instances** | `403` (incl. `18` active cells, `5× ASPAD00`, `2× PVDD01`, `2× PVSS01`, `252× FILLER`, `OS0403_SN`, `OS_SCL_logo$1`, `122` via cells) | `gds_hierarchy.rpt` |

## Synthesized Active Cell Breakdown (`18` Cells)

| Cell Master | Count | Role |
|---|---|---|
| `INVR00` | `2` | Core priority masking inverters (`_2_`, `_3_`) |
| `OR2100` | `1` | `out_core[1] = in[3] \| in[2]` (`_5_`) |
| `OR3100` | `1` | `valid_core = _5_ \| in[1] \| in[0]` (`_6_`) |
| `ORND00` | `1` | `out_core[0]` priority logic (`_4_`) |
| `INVR02` | `3` | Output driver stage 1 (`u_drv_out0_a`, `u_drv_out1_a`, `u_drv_val_a`) |
| `INVR05` | `3` | Output driver stage 2 (`u_drv_out0_b`, `u_drv_out1_b`, `u_drv_val_b`) |
| `IPAD00` | `4` | CMOS Input Pads (`in[0..3]`) |
| `OTPD02` | `3` | 4 mA Push-Pull Output Pads (`out[0..1]`, `valid`) |
