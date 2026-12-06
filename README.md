# Priority Encoder ASIC Design – SCL 0.8 µm CMOS

![Technology](https://img.shields.io/badge/Foundry-SCL%200.8%C2%B5m%20CP8D-1b365d)
![Silicon ID](https://img.shields.io/badge/Silicon%20ID-OS0403-0f766e)
![Die Size](https://img.shields.io/badge/Die%20Size-2.0mm%20%C3%97%202.0mm%20(16%20Pads)-0369a1)
![STA](https://img.shields.io/badge/OpenSTA-Max%2010.26ns%20(%2B4.74ns%20Slack)-16a34a)
![DRC](https://img.shields.io/badge/KLayout%20DRC-0%20Violations-16a34a)
![Sim](https://img.shields.io/badge/Verification-24%2F24%20RTL%20%7C%20Equiv%20%7C%20SDF%20PASS-2563eb)
![License](https://img.shields.io/badge/License-MIT-blue)

---

## 1. Abstract

This repository documents the complete **RTL-to-GDSII physical implementation and verification** of a **4-to-2 Combinational Priority Encoder ASIC (`priority_encoder` — Silicon ID `OS0403`)** targeting the **Semi-Conductor Laboratory (SCL) `0.8 µm` CMOS (`open_source_scl_cp8d`)** technology node. Implemented as a purely combinational, clockless, and reset-free architecture (`priority_encoder_core.v` wrapped with SCL I/O pads in `priority_encoder_io.v`), the design encodes four active-high request inputs (`in[3:0]`, priority `in[3] > in[2] > in[1] > in[0]`) into a 2-bit binary index (`out[1:0]`) and a `valid` indicator. Synthesized with **Yosys 0.9** (`18` cells total), formally verified (`3/3` `$equiv` outputs proved equivalent), and integrated into the official `2.0 × 2.0 mm` (`frame2mmx2mm.gds`) 16-pad frame via **OpenROAD** and **KLayout**, the chip achieves **`10.26 ns` worst-case max-corner propagation delay** (`+4.74 ns` slack against a `15.00 ns` budget), **`0` OpenROAD routing/antenna violations**, **`0` KLayout DRC violations across `71` rule categories**, and **`24/24` passing checks** across pre-layout RTL, post-synthesis gate-level, and post-layout SDF timing simulations.

---

## 2. Introduction

Priority encoders are fundamental combinational building blocks in interrupt controllers, bus arbiters, address decoders, and high-speed data-routing subsystems, resolving multiple simultaneous requests to the highest-priority active index in a single propagation pass. This project takes a 4-to-2 active-high priority encoder (`priority_encoder`) from **Verilog-2001 RTL** through **Verilator/Icarus Verilog verification**, **Yosys synthesis and formal equivalence**, **OpenROAD floorplanning, power planning, placement, and dual-layer routing**, **OpenRCX parasitic extraction**, **multi-corner OpenSTA timing signoff**, and **KLayout GDSII assembly (`OS0403`)**.

---

## 3. Design Objectives

- Implement a deterministic, 100% combinational 4-to-2 priority encoder with active-high priority order `in[3] > in[2] > in[1] > in[0]` and explicit `valid` signaling.
- Eliminate clock and reset overhead (`0` sequential elements; CTS not required).
- Ensure robust off-chip drive capability (`5.0 pF` board load) by inserting explicit two-stage `INVR02 → INVR05` buffers ahead of `OTPD02` `4 mA` output pads.
- Integrate cleanly into the official `2.0 mm × 2.0 mm` SCL CP8D pad frame (`frame2mmx2mm.gds`) with `OS0403_SN` silicon marking.
- Close multi-corner combinational timing within a `15.00 ns` max delay budget and achieve `0` KLayout DRC violations across all `71` foundry rules.

---

## 4. Priority Encoder Working Principle

A 4-to-2 priority encoder inspects four input lines `in[3:0]` simultaneously and outputs the binary index `out[1:0]` of the **highest-indexed active (`1`) input**:
- If `in[3] == 1`, `out = 2'b11` and `valid = 1` regardless of `in[2:0]`.
- Otherwise if `in[2] == 1`, `out = 2'b10` and `valid = 1` regardless of `in[1:0]`.
- Otherwise if `in[1] == 1`, `out = 2'b01` and `valid = 1` regardless of `in[0]`.
- Otherwise if `in[0] == 1`, `out = 2'b00` and `valid = 1`.
- If `in == 4'b0000`, `out = 2'b00` and `valid = 0` to distinguish "no active input" from `in[0] == 1`.

---

## 5. RTL Architecture

<p align="center">
  <img src="images/architecture/priority_encoder_architecture.png" width="95%" alt="Priority Encoder ASIC Hardware Architecture"/>
</p>

The architecture separates core combinational logic ([`priority_encoder_core.v`](rtl/source/priority_encoder_core.v)) from physical I/O pad cells and output buffers ([`priority_encoder_io.v`](rtl/source/priority_encoder_io.v)):
- **Input Stage**: `4× IPAD00` CMOS input pads (`u_pad_in_0..3`) bring `in[3:0]` into internal core signals `in_core[3:0]`.
- **Core Combinational Logic (`priority_encoder_core`)**: `5` standard logic cells (`2× INVR00`, `1× OR2100`, `1× OR3100`, `1× ORND00`) evaluate `out_core[1:0]` and `valid_core`.
- **Output Driver Chains**: Three `(* keep = "true" *)` non-inverting `INVR02 → INVR05` buffer chains satisfy `OTPD02/IN1` `0.135 pF` input pin capacitance and slew constraints.
- **Output Stage**: `3× OTPD02` `4 mA` push-pull CMOS output pads drive external pins `out[1:0]` and `valid`.

---

## 6. Functional Description

In [`priority_encoder_core.v`](rtl/source/priority_encoder_core.v), a combinational `always @(*)` `if / else if` cascade implements the minimized Boolean equations synthesized into SCL CP8D cells:
- `out_core[1] = in_core[3] | in_core[2]` (`OR2100` instance `_5_`)
- `out_core[0] = in_core[3] | (~in_core[2] & in_core[1])` (`INVR00` `_2_`, `_3_` + `ORND00` `_4_`)
- `valid_core = (in_core[3] | in_core[2]) | in_core[1] | in_core[0]` (`OR3100` `_6_`)

---

## 7. Input and Output Specifications

| Port | Width | Direction | Pad Cell | Padframe Slot (Side) | Description |
|---|---|---|---|---|---|
| `in[3:0]` | `4` | Input | `4× IPAD00` | `PAD1..PAD4` (South) | Active-high request inputs (`in[3]` highest priority) |
| `out[1:0]` | `2` | Output | `2× OTPD02` | `PAD10` (`out[0]`), `PAD9` (`out[1]`) (North) | 2-bit binary code of highest-priority active input |
| `valid` | `1` | Output | `1× OTPD02` | `PAD8` (North) | High (`1`) when any `in[3:0]` bit is `1`; `0` when `in == 4'b0000` |
| `VDD` / `GROUND` | `2 + 2` | Supply | `PVDD01`, `PVSS01` | West & East edges | `5.0 V` nominal power and `0.0 V` ground pads |
| Spare ESD | `5` | Unconnected | `5× ASPAD00` | `PAD5..PAD7`, `PAD11..PAD12` | Unconnected spare ESD pads in official `2×2 mm` frame |

> No `clk` or `rst_n` pins exist in the design (`0` sequential elements).

---

## 8. Truth Table

Extracted directly from [`priority_encoder_core.v`](rtl/source/priority_encoder_core.v) and verified against [`reference_outputs.txt`](verification/testbench/reference_outputs.txt):

| `in[3]` | `in[2]` | `in[1]` | `in[0]` | `out[1]` | `out[0]` | `valid` | Active Priority Winner |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|---|
| `0` | `0` | `0` | `0` | `0` | `0` | `0` | None (idle / invalid) |
| `0` | `0` | `0` | `1` | `0` | `0` | `1` | `in[0]` (lowest priority) |
| `0` | `0` | `1` | `X` | `0` | `1` | `1` | `in[1]` |
| `0` | `1` | `X` | `X` | `1` | `0` | `1` | `in[2]` |
| `1` | `X` | `X` | `X` | `1` | `1` | `1` | `in[3]` (highest priority) |

---

## 9. RTL Module Hierarchy

```text
priority_encoder                    (rtl/source/priority_encoder_io.v — Top-Level Chip)
├── u_pad_in_0..3                   (4× IPAD00 CMOS Input Pads)
├── u_core : priority_encoder_core  (rtl/source/priority_encoder_core.v — Core Logic)
├── u_drv_out0_a/b                  (INVR02 -> INVR05 Buffer Chain for out[0])
├── u_drv_out1_a/b                  (INVR02 -> INVR05 Buffer Chain for out[1])
├── u_drv_val_a/b                   (INVR02 -> INVR05 Buffer Chain for valid)
└── u_pad_out_0, _out_1, _valid     (3× OTPD02 4 mA Output Pads)
```

---

## 10. Technology Information

- **Foundry / PDK**: Semi-Conductor Laboratory (SCL) `0.8 µm` Digital CMOS PDK (`open_source_scl_cp8d`)
- **Pad Frame**: Official `2.0 × 2.0 mm` SCL CP8D frame (`frame2mmx2mm.gds`, `16` peripheral pads + `OS_SCL_logo$1`)
- **Operating Voltage**: `5.0 V` nominal (`VDD = 5.0 V`, `GROUND = 0.0 V`)
- **Routing Stack**: `2` metal layers (`metal1` horizontal, `metal2` vertical)
- **Signoff Corners**: Multi-corner Liberty characterization (`typ`, `min`, `max`), `0.95`/`1.05` OCV derating

---

## 11. Software and EDA Tools Used

| Tool | Version / Build | Role in Flow |
|---|---|---|
| **Verilator** | `5.050` | RTL lint & elaboration check ([`verilator_lint_core.log`](verification/simulation/verilator_lint_core.log)) |
| **Icarus Verilog (`iverilog` / `vvp`)** | Open-source | Pre-layout RTL, post-synthesis, and post-layout SDF timing simulations |
| **Yosys** | `0.9` | Delay-oriented RTL synthesis (`DELAY 0`) and formal equivalence (`equiv_synth.ys`) |
| **OpenROAD** | Local + OpenLane Docker (`ff5509f65b17`) | Floorplan, PDN, placement, global/detailed routing, OpenRCX, OpenSTA |
| **KLayout** | Batch + GUI (`scl_cp8d.lyp`, `cp8d_drc.drc`, `lvs_os_scl_cp8d.lvs`) | DEF→GDS, Metal2 repair, `frame2mmx2mm` merge, `OS0403` integration, DRC, LVS, PNG captures |

---

## 12. Simulation Methodology

Verification was executed using [`tb_priority_encoder.v`](verification/testbench/tb_priority_encoder.v) across **all `16` exhaustive truth-table combinations (`0000`..`1111`) plus `8` reverse & multi-bit priority stress vectors (`24` checks total, `50 ns` settling window per vector)**:

| Verification Stage | Log | Result |
|---|---|---|
| **Pre-Layout RTL Simulation** | [`sim_pre_run.log`](verification/simulation/sim_pre_run.log) | **`24 / 24` checks PASS (`0` errors)** |
| **Formal Equivalence (RTL vs Synth)** | [`formal_equiv_synth.log`](verification/simulation/formal_equiv_synth.log) | **`3 / 3` `$equiv` outputs proved equivalent** |
| **Post-Synthesis Gate-Level Simulation** | [`sim_syn_run.log`](verification/simulation/sim_syn_run.log) | **`24 / 24` checks PASS (`0` errors)** |
| **Post-Layout SDF Timing Simulation** (`priority_encoder_rt_typ.sdf`) | [`sim_post_run.log`](verification/simulation/sim_post_run.log) | **`24 / 24` checks PASS (`0` errors)** |

<p align="center">
  <img src="images/simulation/simulation_waveform.png" width="95%" alt="Post-Layout SDF Simulation Waveform"/>
</p>

---

## 13. Synthesis Methodology

Synthesized via [`yosys_synth.tcl`](physical_design/scripts/openlane/yosys_synth.tcl) (`DELAY 0` strategy):
- **Check Pass** ([`1-synthesis.chk.rpt`](results/synthesis/1-synthesis.chk.rpt)): `0` problems.
- **Cell Count** ([`1-synthesis.stat.rpt`](results/synthesis/1-synthesis.stat.rpt)): `18` cells total (`2× INVR00`, `3× INVR02`, `3× INVR05`, `1× OR2100`, `1× OR3100`, `1× ORND00`, `4× IPAD00`, `3× OTPD02`).
- **Module Area**: `1,216.020` PDK area units (`15` wires, `29` wire bits, `0` sequential memories/FFs).

---

## 14. RTL-to-GDSII Implementation Flow

```text
  Verilog RTL (core + io) ─► Verilator Lint & Pre-Layout Sim ─► Yosys Synthesis & Formal Equiv
                                                                             │
  OpenROAD Placement (GPL+DPL) ◄─ OpenROAD PDN Rings ◄─ OpenROAD 2x2mm Floorplan (FS rows stripped)
         │
         ▼
  CTS: NOT REQUIRED (0 FFs) ─► OpenROAD GRT/DRT + 252 Fillers ─► OpenRCX SPEF + Multi-Corner OpenSTA
                                                                             │
  Final GDSII (OS0403) ◄─ KLayout DRC/LVS ◄─ M2 Repair + frame2mmx2mm Merge ◄─ Post-Layout SDF Sim
```

For stage-by-stage details, see [`docs/design_flow.md`](docs/design_flow.md).

---

## 15. Physical Design Implementation

- **Floorplan & Padframe** ([`floorplan.log`](physical_design/floorplan/floorplan.log), [`padframe_integration.rpt`](physical_design/signoff/padframe_integration.rpt)): `2000 × 2000 µm` die, `19` odd (`FS`) rows removed leaving `20` `N` rows (`503.10, 507.00 → 1497.60, 1495.65 µm`), `L11:0` XOR against `frame2mmx2mm.gds` = `0.000000 µm²` (`18/18` openings aligned).
- **Placement** ([`global_placement.log`](physical_design/placement/global_placement.log), [`detailed_placement.log`](physical_design/placement/detailed_placement.log)): `11` movable standard cells (`4,481.772 µm²`, `0.889%` utilization), `0` legalizer displacement, `7,450.9 µm` HPWL.
- **CTS** ([`cts_decision.md`](physical_design/cts/cts_decision.md)): **NOT REQUIRED** (`0` flip-flops/latches).
- **Routing & Extraction** ([`routing_docker.log`](physical_design/routing/routing_docker.log), [`rcx.log`](physical_design/routing/rcx.log)): `7,305 µm` wirelength (`2,311 µm` M1 + `4,993 µm` M2), `32` signal vias, `0` DRT violations, `0` antenna violations, `252` fillers (`FILLER1..6`), `22` nets extracted (`40` rsegs, `44` coupling caps).

---

## 16. Actual Physical Design Results

| Parameter | Actual Result |
|---|---|
| **Design** | Priority Encoder (`4`-to-`2` combinational) |
| **Technology** | SCL `0.8 µm` CP8D (`open_source_scl_cp8d`) |
| **Top module** | `priority_encoder` (wraps `priority_encoder_core`) |
| **Input width** | `4` bits (`in[3:0]`) |
| **Output width** | `3` bits (`out[1:0]` + `valid`) |
| **Die area** | `2000 × 2000 µm` (`4.00 mm²`, `config.json` & `frame2mmx2mm.gds`) |
| **Core area** | `1000 × 1000 µm` target (`500, 500 → 1500, 1500 µm`); `983,212.425 µm²` snapped site grid (`503.10, 507.00 → 1497.60, 1495.65 µm`) |
| **Standard cell count** | `18` synthesized cells (`11` core std cells + `7` signal pads); `403` total GDS instances (`+5 ASPAD00`, `+2 PVDD01`, `+2 PVSS01`, `+252 FILLER1..6`, `+122` vias, `OS0403_SN`, `OS_SCL_logo$1`) |
| **Operating frequency** | Not applicable — purely combinational (`0` clock ports, `15.00 ns` max combinational delay constraint in `io_constraints.sdc`) |
| **Setup slack** | **`+4.74 ns`** (`MAX` corner: `10.26 ns` arrival vs `15.00 ns` `set_max_delay`, `WNS = 0.00 ns`, `TNS = 0.00 ns`); `+8.81 ns` (`TYP`), `+10.52 ns` (`MIN`) |
| **Hold slack** | **`+2.58 ns`** (`MIN` corner min path `in[2] → out[0]` vs `0.00 ns` `set_min_delay`); `+3.88 ns` (`TYP` corner) |
| **Power** | **`3.22 nW`** static/idle total (`TYP` corner: `3.19 nW` leakage `99.0%`, `14.0 pW` internal, `18.2 pW` switching; `1.69 nW` comb + `1.53 nW` pads) |
| **DRC status** | **PASS — `0` violations** across all `71` SCL CP8D rules (`drc_summary.txt`, `final_drc.lyrdb`, `scl_drc.txt`) |
| **LVS status** | **Official untouched-PDK LVS: Top-level `priority_encoder` + `10/12` circuits `Match`**, vendor `IPAD00` fails due to external PDK `L36:0` `dnwellpsub` gap; **Isolated diagnostic respin: `11/12` `Match` (`IPAD00` matches cleanly; spare `ASPAD00` unrouted pin expected)** |

> Note: `15.00 ns` in `io_constraints.sdc` is a combinational pad-to-pad `set_max_delay` budget rather than a clocked frequency limit; `power_typ.rpt` reflects OpenSTA static/default-toggle power (`3.22 nW`) because no clock or dynamic switching activity VCD was fed into OpenSTA.

<p align="center">
  <img src="images/layout/11_sta_and_cell_breakdown.png" width="95%" alt="Synthesis Cell Inventory, Multi-Corner STA and Power Summary"/>
</p>

---

## 17. Timing Analysis

Extracted from [`sta_max.rpt`](results/timing/sta_max.rpt), [`sta_typ.rpt`](results/timing/sta_typ.rpt), [`sta_min.rpt`](results/timing/sta_min.rpt), and [`sta.log`](physical_design/signoff/sta.log):

| Corner | Path Type | Critical Path | Arrival Time | Constraint | Slack | Status |
|---|---|---|---|---|---|---|
| `MAX` (Slow) | `max` | `in[2] → valid` | `10.26 ns` | `15.00 ns` | **`+4.74 ns`** | **MET** |
| `MAX` (Slow) | `max` | `in[2] → out[1]` | `8.61 ns` | `15.00 ns` | **`+6.39 ns`** | **MET** |
| `TYP` | `max` | `in[2] → valid` | `6.19 ns` | `15.00 ns` | **`+8.81 ns`** | **MET** |
| `MIN` (Fast) | `max` | `in[3] → valid` | `4.48 ns` | `15.00 ns` | **`+10.52 ns`** | **MET** |
| `TYP` | `min` | `in[2] → out[0]` | `3.88 ns` | `0.00 ns` | **`+3.88 ns`** | **MET** |
| `MIN` (Fast) | `min` | `in[2] → out[0]` | `2.58 ns` | `0.00 ns` | **`+2.58 ns`** | **MET** |

---

## 18. Area Analysis

- **Die Footprint**: `2000 × 2000 µm` (`4.00 mm²` official `2 × 2 mm` pad frame).
- **Core Area**: `983,212.425 µm²` (`20` `N` rows after odd `FS` row removal).
- **Active Stdcell Area**: `4,481.772 µm²` (`0.889%` utilization in `global_placement.log`; `1,216.020` PDK units in `1-synthesis.stat.rpt`), leaving ample routing headroom and filled with `252` `FILLER1..6` cells.
- See [`results/area/area_and_cell_summary.md`](results/area/area_and_cell_summary.md).

---

## 19. Power Analysis

From [`results/power/power_typ.rpt`](results/power/power_typ.rpt) (`OpenSTA report_power -corner typ`):
- **Combinational**: `0.533 pW` internal, `0.841 pW` switching, `1.69 nW` leakage → `1.69 nW` (`52.5%`)
- **I/O Pads**: `13.4 pW` internal, `17.4 pW` switching, `1.50 nW` leakage → `1.53 nW` (`47.5%`)
- **Sequential**: `0.00 W` (`0.0%`, clockless combinational)
- **Total (`typ`)**: **`3.22 nW`** (`99.0%` static leakage)

> [`power_max.rpt`](results/power/power_max.rpt) shows `-36.4 pW` pad internal power from the slow-corner Liberty table convention (`3.08 nW` total).

---

## 20. DRC and LVS Verification

- **DRC (`cp8d_drc.drc`)**: [`drc_summary.txt`](results/drc/drc_summary.txt) and [`final_drc.lyrdb`](results/drc/final_drc.lyrdb) verify **`0` violations across all `71` rule categories**.
- **LVS (`lvs_os_scl_cp8d.lvs`)**:
  - **Official untouched PDK** ([`lvs_official_summary.rpt`](results/lvs/lvs_official_summary.rpt)): `priority_encoder` top circuit, all `6` standard cells, `OTPD02`, `PVDD01`, and `PVSS01` match (`10/12`); vendor `IPAD00` has an external PDK `L36:0` `dnwellpsub` gap.
  - **Isolated Diagnostic Respin** ([`lvs_diag_summary.rpt`](results/lvs/lvs_diag_summary.rpt)): `IPAD00` matches cleanly (`11/12` match; only spare `ASPAD00` unconnected pin `PADIN` differs by design).

---

## 21. Final GDSII Layout

Final signoff GDSII: [`gds/final/OS0403_priority_encoder_04122026_v0.gds`](gds/final/OS0403_priority_encoder_04122026_v0.gds) (`225,088` bytes, top cell `priority_encoder`, MD5 `862e4670e7c2ec937648367d7cd4f757`, SHA256 `b2f0c3b6c186851e71aa3d2faa070791ee83c601d72a72fc572759339d646d18`).

### Complete Chip & Official `2 × 2 mm` Padframe (`OS0403`)
<p align="center">
  <img src="images/layout/01_complete_chip.png" width="48%" alt="Complete 2x2mm Priority Encoder Chip"/>
  <img src="images/layout/02_complete_2x2_padframe.png" width="48%" alt="2x2mm Padframe Integration"/>
</p>

### Core Placement, Power/Ground Network & Routed Layout
<p align="center">
  <img src="images/layout/03_core_placement.png" width="32%" alt="Core Standard Cell Placement"/>
  <img src="images/layout/04_power_ground_network.png" width="32%" alt="Power and Ground Ring Network"/>
  <img src="images/layout/05_routed_layout.png" width="32%" alt="Routed Core Layout"/>
</p>

### `OS0403` Silicon Number, Padframe Detail & DRC-Clean Signoff View
<p align="center">
  <img src="images/layout/06_silicon_number_OS0403.png" width="32%" alt="OS0403 Silicon Number Detail"/>
  <img src="images/layout/09_padframe_detail.png" width="32%" alt="Padframe Bonding Detail"/>
  <img src="images/layout/10_final_chip_detail.png" width="32%" alt="Final Chip Core and Pad Detail"/>
</p>

---

## 22. Applications

- Hardware interrupt prioritization and vector encoding in microcontrollers and embedded SoCs.
- Fast combinational request resolution for small-scale bus arbiters and DMA channel selectors.
- MPW silicon test-vehicle validation of SCL `0.8 µm` CP8D `2 × 2 mm` pad-frame integration (`OS0403`).

---

## 23. Repository Structure

```text
priority-encoder-asic-scl08u/
├── README.md
├── LICENSE
├── .gitignore
├── rtl/
│   ├── README.md
│   └── source/                  # priority_encoder_core.v, priority_encoder_io.v
├── verification/
│   ├── README.md
│   ├── testbench/               # tb_priority_encoder.v, reference_outputs.txt
│   └── simulation/              # Pre-layout, synthesis, formal equiv, SDF sim & lint logs
├── constraints/                 # io_constraints.sdc, pin_order.cfg, padframe_2x2_mapping.md
├── physical_design/
│   ├── config/                  # config.json, env_setup.sh
│   ├── scripts/                 # OpenLane/OpenROAD TCLs, KLayout Python scripts, flow scripts
│   ├── synthesis/               # Synthesized netlists & Yosys logs
│   ├── floorplan/               # Floorplan & PDN logs + SDC
│   ├── placement/               # Global & detailed placement logs
│   ├── cts/                     # CTS decision & log (NOT REQUIRED)
│   ├── routing/                 # Post-route sim netlist + routing & OpenRCX logs
│   └── signoff/                 # Signoff SDFs, SDC, STA log, hierarchy & marking reports
├── results/
│   ├── synthesis/               # Yosys stat, check & longest-path reports
│   ├── timing/                  # Placement & multi-corner OpenSTA + DRV reports
│   ├── area/                    # Area & cell distribution summary
│   ├── power/                   # OpenSTA typical & max power reports
│   ├── drc/                     # 0-violation KLayout DRC report & summary
│   └── lvs/                     # Official & diagnostic LVS summaries
├── gds/
│   ├── README.md
│   └── final/                   # OS0403_priority_encoder_04122026_v0.gds + MD5/SHA256 checksums
├── docs/                        # Project analysis, architecture, design flow, implementation & summary
└── images/                      # Architecture diagram, VCD waveform, STA chart & 10 KLayout PNGs
```

---

## 24. How to Reproduce the Design

### 1. Run Pre-Layout RTL Simulation (with SCL `cp8d.v`)
```bash
mkdir -p /tmp/pe_sim && cd /tmp/pe_sim
iverilog -g2001 -Wall -Dfunctional -o sim.vvp \
  $PDK_ROOT/$PDK/libs.ref/digital_cp8d/verilog/cp8d.v \
  /path/to/priority-encoder-asic-scl08u/rtl/source/priority_encoder_core.v \
  /path/to/priority-encoder-asic-scl08u/rtl/source/priority_encoder_io.v \
  /path/to/priority-encoder-asic-scl08u/verification/testbench/tb_priority_encoder.v
vvp sim.vvp
```
*(Or instantiate `priority_encoder_core` directly for PDK-free core-only RTL simulation.)*

### 2. Inspect Final GDSII & Verify Checksums
```bash
cd gds/final
md5sum -c OS0403_MD5_Checksum.txt
klayout OS0403_priority_encoder_04122026_v0.gds
```

### 3. Re-Run Full RTL-to-GDSII Flow
Configure `PDK_ROOT`, `PDK=scl_cp8d`, and `frame2mmx2mm.gds` paths in [`physical_design/scripts/flow/run_all.sh`](physical_design/scripts/flow/run_all.sh) and run it inside the SCL CP8D OpenLane/KLayout environment.

---

## 25. Author Information

- **Author**: **LOGESH1306**
- **GitHub Profile**: [https://github.com/LOGESH1306](https://github.com/LOGESH1306)
- **Repository**: [https://github.com/LOGESH1306/priority-encoder-asic-scl08u](https://github.com/LOGESH1306/priority-encoder-asic-scl08u)
- **Technology**: Semi-Conductor Laboratory (SCL) `0.8 µm` CMOS (`open_source_scl_cp8d`) — Silicon ID `OS0403`
