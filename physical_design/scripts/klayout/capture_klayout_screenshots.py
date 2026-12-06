#!/usr/bin/env python3
"""Capture the 10 required KLayout PNG screenshots from priority_encoder_FINAL.gds."""
import os
import pya

gds_path = globals().get("gds", "")
out_dir = globals().get("out_dir", "")
lyp_path = globals().get("lyp", "")
drc_path = globals().get("drc", "")
if not gds_path or not out_dir:
    raise SystemExit(
        "Usage: klayout -e -rd gds=... -rd out_dir=... [-rd lyp=...] [-rd drc=...] -r capture_klayout_screenshots.py"
    )

os.makedirs(out_dir, exist_ok=True)

ly = pya.Layout()
ly.read(gds_path)
top = ly.top_cells()[0]

pad_names = {"IPAD00", "IPSH00", "OTPD02", "ASPAD00", "SPAD00", "PVDD01", "PVSS01", "CORNER", "OS_SCL_logo$1", "OS0403_SN"}
filler_names = {"FILLER1", "FILLER2", "FILLER3", "FILLER4", "FILLER5", "FILLER6"}

core_box = pya.DBox()
os_box = None
sample_cell_box = None
for inst in top.each_inst():
    cn = inst.cell.name
    bb = inst.dbbox()
    if cn == "OS0403_SN":
        os_box = bb
    elif cn not in pad_names and cn not in filler_names and not cn.startswith("VIA_"):
        core_box += bb
        if cn in ("ORND00", "OR3100", "OR2100", "INVR05") and sample_cell_box is None:
            sample_cell_box = bb

if core_box.empty():
    core_box = pya.DBox(500.0, 500.0, 2500.0, 2500.0)
if os_box is None:
    os_box = pya.DBox(340.0, 325.0, 610.0, 385.0)
if sample_cell_box is None:
    sample_cell_box = pya.DBox(core_box.center().x - 30.0, core_box.center().y - 30.0,
                                core_box.center().x + 30.0, core_box.center().y + 30.0)

cx, cy = core_box.center().x, core_box.center().y

view = pya.LayoutView()
view.load_layout(gds_path, True)
if lyp_path and os.path.isfile(lyp_path):
    view.load_layer_props(lyp_path)
if drc_path and os.path.isfile(drc_path):
    try:
        view.load_rdb(drc_path)
    except Exception:
        pass
view.max_hier()

shots = [
    ("01_complete_chip.png", pya.DBox(-100.0, -100.0, 2100.0, 2100.0), 1600, 1600),
    ("02_complete_2x2_padframe.png", pya.DBox(-50.0, -50.0, 2050.0, 2050.0), 1600, 1600),
    ("03_core_placement.png", core_box.enlarged(120.0), 1600, 1200),
    ("04_power_ground_network.png", pya.DBox(180.0, 620.0, 750.0, 1280.0), 1400, 1400),
    ("05_routed_layout.png", core_box.enlarged(220.0), 1500, 1500),
    ("06_silicon_number_OS0403.png", os_box.enlarged(35.0), 1600, 900),
    ("07_layer_view.png", sample_cell_box.enlarged(15.0), 1400, 1200),
    ("08_final_drc_view.png", pya.DBox(-50.0, -50.0, 2050.0, 2050.0), 1600, 1600),
    ("09_padframe_detail.png", pya.DBox(-20.0, -20.0, 1500.0, 520.0), 1600, 800),
    ("10_final_chip_detail.png", pya.DBox(-20.0, 1200.0, 1200.0, 2020.0), 1500, 1100),
]

for fname, box, w, h in shots:
    view.zoom_box(box)
    out_png = os.path.join(out_dir, fname)
    view.save_image(out_png, w, h)
    print(f"Saved {out_png} ({os.path.getsize(out_png)} bytes) box={box}")
