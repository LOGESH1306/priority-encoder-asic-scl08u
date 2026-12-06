# Project Summary — Priority Encoder ASIC (`priority_encoder` / `OS0403`)

- **Design**: 4-to-2 Combinational Priority Encoder (`priority_encoder`), `4`-bit input `in[3:0]`, `2`-bit encoded output `out[1:0]`, `valid` indicator.
- **Technology**: SCL `0.8 µm` CMOS (`open_source_scl_cp8d`), `5.0 V` nominal, `2` routing metal layers.
- **Die / Padframe**: `2000 × 2000 µm` (`2 × 2 mm` `frame2mmx2mm.gds`), `16` peripheral pads (`4× IPAD00`, `3× OTPD02`, `5× ASPAD00`, `2× PVDD01`, `2× PVSS01`), `OS0403_SN` silicon marking.
- **Verification**: `24/24` pre-layout, `3/3` `$equiv` formal equivalence, `24/24` post-synthesis, `24/24` post-layout SDF simulation checks **PASS**.
- **Timing**: `15.00 ns` combinational max delay constraint met across all corners (`MAX`: `10.26 ns` / slack `+4.74 ns`; `TYP`: `6.19 ns` / slack `+8.81 ns`; `MIN`: `2.58..4.48 ns` / slack `+10.52 ns`).
- **Physical Signoff**: `0` OpenROAD routing/antenna errors, `0` KLayout DRC violations (`71` rules), top-level LVS `Match` (`IPAD00` vendor PDK `L36:0` note documented).
- **Final GDSII**: `OS0403_priority_encoder_04122026_v0.gds` (`225,088` bytes, MD5 `862e4670e7c2ec937648367d7cd4f757`).
