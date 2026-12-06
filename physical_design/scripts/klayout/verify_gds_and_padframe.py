#!/usr/bin/env python3
"""Verify GDS hierarchy, DBU, die bbox, flat ASPAD00, OS0403_SN, and L11:0 XOR against official frame3mmx3mm.gds."""
import os
import pya

gds_path = globals().get("gds", "")
frame_path = globals().get("frame_gds", "")
rpt_dir = globals().get("rpt_dir", ".")
if not gds_path or not frame_path:
    raise SystemExit("Usage: klayout -b -zz -rd gds=... -rd frame_gds=... -rd rpt_dir=... -r verify_gds_and_padframe.py")

os.makedirs(rpt_dir, exist_ok=True)

ly = pya.Layout()
ly.read(gds_path)
top_cells = ly.top_cells()
assert len(top_cells) == 1, f"Expected 1 top cell, got {[c.name for c in top_cells]}"
top = top_cells[0]

ghosts = [c.name for c in ly.each_cell() if c.is_ghost_cell()]
seen = {}
dups = []
for c in ly.each_cell():
    seen[c.name] = seen.get(c.name, 0) + 1
    if seen[c.name] > 1:
        dups.append(c.name)

counts = {}
for inst in top.each_inst():
    counts[inst.cell.name] = counts.get(inst.cell.name, 0) + 1

aspad_cell = ly.cell("ASPAD00")
aspad_sub = [i.cell.name for i in aspad_cell.each_inst()] if aspad_cell else []

os_cnt = counts.get("OS0403_SN", 0)
li999 = ly.find_layer(999, 0)
r_999 = pya.Region(top.begin_shapes_rec(li999)) if li999 is not None else pya.Region()

hier_lines = [
    "=" * 80,
    "RUN_FINAL_2X2 GDS HIERARCHY & INTEGRITY REPORT",
    "=" * 80,
    f"GDS File                   : {gds_path}",
    f"Database Unit (um)         : {ly.dbu}",
    f"Top Cell                   : {top.name}",
    f"Top Cell Bounding Box (um) : {top.dbbox()}",
    f"Unique Cell Definitions    : {ly.cells()}",
    f"Top-Level Instances        : {sum(counts.values())}",
    f"Ghost / Missing Cell Refs  : {len(ghosts)} {ghosts}",
    f"Duplicate Cell Names       : {len(dups)} {dups}",
    f"ASPAD00 Sub-Instances      : {len(aspad_sub)} {aspad_sub} (must be 0 = flat)",
    f"OS0403_SN Instances        : {os_cnt} (must be 1)",
    f"Layer 999:0 Polygons       : {r_999.count()} (PDK max allowed = 2)",
    "",
    "--- Master Breakdown ---",
]
for k in sorted(counts):
    hier_lines.append(f"  {k:24s} : {counts[k]}")

with open(os.path.join(rpt_dir, "gds_hierarchy.rpt"), "w") as f:
    f.write("\n".join(hier_lines) + "\n")

assert len(ghosts) == 0, f"Ghost cells: {ghosts}"
assert len(dups) == 0, f"Duplicate cells: {dups}"
assert len(aspad_sub) == 0, f"ASPAD00 is not flat: {aspad_sub}"
assert os_cnt == 1, f"OS0403_SN count={os_cnt}"
assert r_999.count() <= 2, f"999/0 count={r_999.count()} > 2"
assert abs(top.dbbox().left) < 1e-6 and abs(top.dbbox().bottom) < 1e-6, f"Unexpected origin: {top.dbbox()}"
assert abs(top.dbbox().right - 2000.0) < 1e-3 and abs(top.dbbox().top - 2000.0) < 1e-3, f"Unexpected die size: {top.dbbox()}"

lyf = pya.Layout()
lyf.read(frame_path)
topf = lyf.top_cells()[0]

li11_chip = ly.find_layer(11, 0)
li11_frm = lyf.find_layer(11, 0)
r_chip_all = pya.Region(top.begin_shapes_rec(li11_chip))
os_inst_box = None
for inst in top.each_inst():
    if inst.cell.name == "OS0403_SN":
        os_inst_box = inst.bbox()
        break
r_chip_pads = r_chip_all - pya.Region(os_inst_box) if os_inst_box is not None else r_chip_all
r_frm = pya.Region(topf.begin_shapes_rec(li11_frm))
r_xor = r_chip_pads ^ r_frm

pad_lines = [
    "=" * 80,
    "PADFRAME INTEGRATION & ALIGNMENT REPORT",
    "=" * 80,
    f"Chip GDS         : {gds_path}",
    f"Official Frame   : {frame_path}",
    f"Chip BBox (um)   : {top.dbbox()}",
    f"Frame BBox (um)  : {topf.dbbox()}",
    f"Chip L11:0 Pads  : {r_chip_pads.count()} (excluding OS0403_SN marking)",
    f"Frame L11:0 Pads : {r_frm.count()}",
    f"L11:0 XOR Area   : {r_xor.area() * (ly.dbu ** 2):.6f} um^2 (count={r_xor.count()})",
    f"OS_SCL_logo$1    : {'PRESENT' if 'OS_SCL_logo$1' in counts else 'MISSING'}",
    f"Alignment Status : {'PASS' if (r_xor.count() == 0 and r_chip_pads.count() == r_frm.count()) else 'FAIL'}",
]
with open(os.path.join(rpt_dir, "padframe_integration.rpt"), "w") as f:
    f.write("\n".join(pad_lines) + "\n")

print("\n".join(pad_lines))
assert r_xor.count() == 0 and r_chip_pads.count() == r_frm.count(), "Padframe XOR failed!"
