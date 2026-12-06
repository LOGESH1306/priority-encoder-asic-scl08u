# Physical Design Implementation Notes

- **Odd-Row (`FS`) Removal**: `floorplan_cp8d.tcl` strips `19` odd (`FS`) rows from the `39` initialized rows, leaving `20` `N`-oriented rows to comply with SCL CP8D well/diffusion abutment rules.
- **Official `2 × 2 mm` Padframe Integration**: `merge_frame2.py` merges the routed core with `frame2mmx2mm.gds` (`L11:0` XOR = `0.000000 µm²`, `18/18` pad openings aligned).
- **Output Driver Sizing**: Explicit `(* keep = "true" *)` `INVR02 → INVR05` buffers in `priority_encoder_io.v` satisfy `OTPD02` `0.135 pF` input pin capacitance and transition limits under `5.0 pF` off-chip board load.
- **Metal2 Width Repair**: `repair_m2_width.py` automatically checks/patches Metal2 `< 2.0 µm` track notches prior to padframe merge.
- **Silicon Marking (`OS0403_SN`)**: `integrate_os0403.py` places `OS0403_SN` (`270 × 60 µm`) in the South pad-to-PDN channel at `(895.000, 325.000) → (1165.000, 385.000) µm` with `0.000000 µm²` overlap and `0.000000 µm²` pre/post XOR residual.
- **LVS Note**: Official untouched-PDK LVS passes at top-level (`priority_encoder`) and across all `6` core cells, `OTPD02`, `PVDD01`, `PVSS01`, while vendor `IPAD00` has an external PDK `L36:0` `dnwellpsub` gap; an isolated diagnostic respin confirms `IPAD00` matches cleanly once that PDK layer gap is bridged.
