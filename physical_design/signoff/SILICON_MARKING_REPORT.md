# Silicon Marking Integration Report (`OS0403`)

## 1. Source GDS Inspection
- **Source GDS**: `/home/echiphub/Downloads/OS0403.gds` (preserved unmodified)
- **Top Cell**: `OS0403_SN`
- **Dimensions**: `270.000 µm × 60.000 µm` (`0,0` to `270,60` µm), DBU = `0.001` µm
- **Subcell Instances**: char_I0 @ (56.300, 29.300), char_I0 @ (105.300, 29.300), char_I4 @ (80.300, 29.300), char_I3 @ (127.500, 29.300)
- **Confirmed Geometry**: Top-level metal/poly/implant shapes for `O`, `S` plus character subcells `char_I0`, `char_I4`, `char_I0`, `char_I3` forming `OS0403`.

## 2. Placement & Clearance Verification
- **Placement Coordinates**: `(895.000, 325.000) µm`
- **Global Bounding Box**: `(895.000, 325.000) -> (1165.000, 385.000) µm`
- **Orientation / Scale**: `R0`, scale `1.0` (geometry and proportions strictly preserved)
- **Location**: Pad-to-PDN perimeter channel (`y > 304.9 µm` pad inner edge, `y < 405.0 µm` outer PDN ring)
- **Clearance Halo**: `>= 5.0 µm` verified clear across all physical layers (`0.000000 µm²` overlap)

## 3. Pre- vs. Post-Integration XOR Verification
| Layer:Datatype | Source Area (µm²) | Pre/Post XOR Area (µm²) | Residual vs `OS0403_SN` (µm²) | Status |
|---|---|---|---|---|
| `8:0` | 2800.725 | 2800.725 | 0.000000 | PASS |
| `10:0` | 2800.725 | 2800.725 | 0.000000 | PASS |
| `9:0` | 2800.725 | 2800.725 | 0.000000 | PASS |
| `3:0` | 2800.725 | 2800.725 | 0.000000 | PASS |
| `1:0` | 2800.725 | 2800.725 | 0.000000 | PASS |
| `5:0` | 2800.725 | 2800.725 | 0.000000 | PASS |
| `6:0` | 2800.725 | 2800.725 | 0.000000 | PASS |
| `2:0` | 2800.725 | 2800.725 | 0.000000 | PASS |
| `4:0` | 2800.725 | 2800.725 | 0.000000 | PASS |
| `7:0` | 2800.725 | 2800.725 | 0.000000 | PASS |
| `11:0` | 2800.725 | 2800.725 | 0.000000 | PASS |
| `28:0` | 16200.000 | 0.000 | 0.000000 | PASS |
| `999:0` | 16200.000 | 16200.000 | 0.000000 | PASS |
