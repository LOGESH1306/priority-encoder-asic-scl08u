# Final GDSII Layout (`gds/final/`)

## Verified Tape-Out Artifact

| Property | Value |
|---|---|
| **Filename** | [`OS0403_priority_encoder_04122026_v0.gds`](final/OS0403_priority_encoder_04122026_v0.gds) |
| **Top Cell** | `priority_encoder` |
| **Die Footprint** | `2000.000 × 2000.000 µm` (`2.0 mm × 2.0 mm`, `frame2mmx2mm.gds`) |
| **Silicon Marking** | `OS0403_SN` at `(895.000, 325.000) → (1165.000, 385.000) µm` |
| **File Size** | `225,088` bytes (`~220 KiB`) |
| **MD5 Checksum** | `862e4670e7c2ec937648367d7cd4f757` ([`OS0403_MD5_Checksum.txt`](final/OS0403_MD5_Checksum.txt)) |
| **SHA256 Checksum** | `b2f0c3b6c186851e71aa3d2faa070791ee83c601d72a72fc572759339d646d18` ([`priority_encoder_FINAL.gds.sha256`](final/priority_encoder_FINAL.gds.sha256)) |
| **KLayout DRC** | `0` violations across `71` SCL CP8D rule categories ([`drc_summary.txt`](../results/drc/drc_summary.txt)) |

## Integrity Verification

```bash
cd gds/final
md5sum -c OS0403_MD5_Checksum.txt
# Expected: OS0403_priority_encoder_04122026_v0.gds: OK
```
