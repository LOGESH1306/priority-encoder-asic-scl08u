# LVS Verification Summary (`lvs_os_scl_cp8d.lvs`)

Two LVS runs are archived directly from the original project reports ([`lvs_official_summary.rpt`](lvs_official_summary.rpt) and [`lvs_diag_summary.rpt`](lvs_diag_summary.rpt)):

## 1. Official Untouched-PDK LVS ([`lvs_official_summary.rpt`](lvs_official_summary.rpt))

- **Matched Circuits (`10 / 12`)**:
  - Top-level: **`priority_encoder` vs `PRIORITY_ENCODER`** → **`Match`** (`0` unmatched devices, `0` unmatched nets, `0` unmatched pins, `0` unmatched subcircuits)
  - Standard cells: `INVR00`, `INVR02`, `INVR05`, `OR2100`, `OR3100`, `ORND00` → **`Match`**
  - Output & supply pads: `OTPD02`, `PVDD01`, `PVSS01` → **`Match`**
- **Mismatches (`2 / 12`)**:
  - `IPAD00`: `NoMatch` (`unmatched device: lay=$8 (dnwellpsub)`, `unmatched net: lay=$7`) caused by an external vendor PDK `L36:0` geometry gap (`1.400 µm` short of `1/0`/`38/0`) inside the untouched PDK `IPAD00` cell.
  - `ASPAD00`: Spare unconnected ESD pad reports `status=Match` with `1` unmatched pin (`lay=None vs sch=PADIN`, since spare pads have no signal pin routed).

## 2. Isolated Diagnostic `L36:0` Respin Copy ([`lvs_diag_summary.rpt`](lvs_diag_summary.rpt))

- When the vendor PDK `IPAD00` `L36:0` gap is isolated in the diagnostic verification copy (`priority_encoder_diag.lvsdb`), **`IPAD00` matches cleanly (`0/0/0/0`)** and **`priority_encoder` achieves `11 / 12` circuit match** (only the spare unconnected `ASPAD00` pin `PADIN` remains unrouted by design, and the log reports `INFO : Congratulations! Netlists match.`).
