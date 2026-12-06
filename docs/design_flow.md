# RTL-to-GDSII Implementation Flow (`RUN_FINAL_2X2`)

Orchestrated by [`run_all.sh`](../physical_design/scripts/flow/run_all.sh):

```text
  RTL DESIGN (priority_encoder_core.v + priority_encoder_io.v)
      │
      ▼
  RTL LINT & PRE-LAYOUT SIM (Verilator 5.050, Icarus Verilog: 24/24 PASS)
      │
      ▼
  SYNTHESIS & FORMAL EQUIV (Yosys 0.9: 18 cells, 3/3 $equiv PASS, 24/24 gate sim)
      │
      ▼
  FLOORPLAN & PDN (OpenROAD: 2x2 mm frame2mmx2mm, 19 FS rows removed, VDD/GROUND rings)
      │
      ▼
  PLACEMENT (OpenROAD GPL + DPL: 0.889% util, 0 legalizer displacement)
      │
      ▼
  CTS: NOT REQUIRED (0 sequential elements, purely combinational)
      │
      ▼
  GLOBAL & DETAILED ROUTING (OpenLane Docker OpenROAD: 7,305 um wire, 32 vias, 252 fillers, 0 DRT/Ant)
      │
      ▼
  PARASITIC EXTRACTION & MULTI-CORNER STA (OpenRCX + OpenSTA: +4.74 ns max slack)
      │
      ▼
  POST-LAYOUT SDF TIMING SIM (Icarus Verilog + priority_encoder_rt_typ.sdf: 24/24 PASS)
      │
      ▼
  GDS MERGE, M2 REPAIR, OS0403 STAMP & DRC/LVS (KLayout: 0 DRC violations, 225,088 B GDSII)
```

All stages above have verified logs and reports archived in `verification/simulation/`, `physical_design/`, and `results/`.
