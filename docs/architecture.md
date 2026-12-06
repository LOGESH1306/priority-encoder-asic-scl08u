# RTL & Chip Architecture (`priority_encoder`)

![Priority Encoder Architecture](../images/architecture/priority_encoder_architecture.png)

## 1. Module Hierarchy

- **Top-Level Chip (`priority_encoder`)**: [`rtl/source/priority_encoder_io.v`](../rtl/source/priority_encoder_io.v)
  - `4× IPAD00` CMOS input pads (`u_pad_in_0..3`, South edge `PAD1..PAD4`)
  - `priority_encoder_core u_core` ([`rtl/source/priority_encoder_core.v`](../rtl/source/priority_encoder_core.v))
  - `3×` Dual-stage output driver chains (`(* keep = "true" *) INVR02 → INVR05` for `out[0]`, `out[1]`, `valid`) sized to meet `OTPD02/IN1` `0.135 pF` capacitive and slew limits
  - `3× OTPD02` 4 mA push-pull CMOS output pads (`u_pad_out_0`, `u_pad_out_1`, `u_pad_valid`, North edge `PAD8..PAD10`)
  - Padframe power/spare cells from `frame2mmx2mm.gds`: `5× ASPAD00`, `2× PVDD01`, `2× PVSS01`, `OS_SCL_logo$1`, `OS0403_SN`

## 2. Synthesized Gate-Level Implementation

Yosys maps `priority_encoder_core` into `5` standard logic cells:
- `out_core[1]` = `OR2100(_5_)` computing `in_core[3] | in_core[2]`
- `out_core[0]` = `INVR00(_2_)`, `INVR00(_3_)`, `ORND00(_4_)` computing `in_core[3] | (~in_core[2] & in_core[1])`
- `valid_core` = `OR3100(_6_)` computing `(in_core[3] | in_core[2]) | in_core[1] | in_core[0]`

## 3. Pin & Pad Mapping (`2 × 2 mm` Official Padframe)

See [`constraints/padframe_2x2_mapping.md`](../constraints/padframe_2x2_mapping.md) for exact coordinates and orientations of all `16` padframe slots.
