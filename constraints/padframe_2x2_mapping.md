# 2 × 2 mm Pad-Frame Integration & Pad-to-Port Mapping (`frame2mmx2mm.gds`)

- **Official PDK Source**: `/opt/pdks/SCL_0.8_µm_PDK/SCL_CP8D_PDK_v1/PadFrame_cp8d/Padframe_database/pad_frame_gds/frame2mmx2mm.gds`
- **Die Boundary**: `(0.000, 0.000)` to `(2000.000, 2000.000)` µm (`2000 × 2000 µm`, DBU `0.001 µm`)
- **Core Boundary**: `(500.000, 500.000)` to `(1500.000, 1500.000)` µm (`1000 × 1000 µm`)
- **Foundry Logo**: `OS_SCL_logo$1` at `(225.000, 60.000)` `R0`

| Frame Pad | Side | Instance Name | Pad Cell | Signal / Net | Direction | Location (µm) | Orientation |
|---|---|---|---|---|---|---|---|
| `PAD1` | South | `u_pad_in_0` | `IPAD00` | `in[0]` | Input | `(350.950, 0.000)` | `MX` |
| `PAD2` | South | `u_pad_in_1` | `IPAD00` | `in[1]` | Input | `(700.950, 0.000)` | `MX` |
| `PAD3` | South | `u_pad_in_2` | `IPAD00` | `in[2]` | Input | `(1050.950, 0.000)` | `MX` |
| `PAD4` | South | `u_pad_in_3` | `IPAD00` | `in[3]` | Input | `(1400.950, 0.000)` | `MX` |
| `PAD5` | East | `u_spare_e0` | `ASPAD00` | Unconnected spare | Spare ESD | `(1695.100, 350.950)` | `MXR90` |
| `VSS_E` | East | `u_vss_e` | `PVSS01` | `GROUND` | Ground | `(1695.100, 700.000)` | `R270` |
| `VDD_E` | East | `u_vdd_e` | `PVDD01` | `VDD` | Power (5V) | `(1695.100, 1050.000)` | `R270` |
| `PAD6` | East | `u_spare_e3` | `ASPAD00` | Unconnected spare | Spare ESD | `(1695.100, 1406.850)` | `R270` |
| `PAD7` | North | `u_spare_n3` | `ASPAD00` | Unconnected spare | Spare ESD | `(1400.950, 1695.100)` | `R0` |
| `PAD8` | North | `u_pad_valid` | `OTPD02` | `valid` | Output | `(1050.950, 1695.100)` | `R0` |
| `PAD9` | North | `u_pad_out_1` | `OTPD02` | `out[1]` | Output | `(700.950, 1695.100)` | `R0` |
| `PAD10` | North | `u_pad_out_0` | `OTPD02` | `out[0]` | Output | `(350.950, 1695.100)` | `R0` |
| `PAD11` | West | `u_spare_w3` | `ASPAD00` | Unconnected spare | Spare ESD | `(0.000, 1406.850)` | `MYR90` |
| `VSS_W` | West | `u_vss_w` | `PVSS01` | `GROUND` | Ground | `(0.000, 1050.000)` | `MYR90` |
| `VDD_W` | West | `u_vdd_w` | `PVDD01` | `VDD` | Power (5V) | `(0.000, 700.000)` | `MYR90` |
| `PAD12` | West | `u_spare_w0` | `ASPAD00` | Unconnected spare | Spare ESD | `(0.000, 350.950)` | `R90` |
