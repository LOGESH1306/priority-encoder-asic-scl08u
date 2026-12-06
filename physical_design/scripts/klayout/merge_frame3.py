#!/usr/bin/env python3
"""Merge official frame3mmx3mm.gds non-pad frame elements into priority_encoder raw GDS."""
import pya

in_gds = globals().get("in_gds", "")
frame_gds = globals().get(
    "frame_gds",
    "/labroot/OpenLane/designs/project_scl_cp8d/priority_encoder/RUN_FINAL_2X2/config/frame3mmx3mm.gds",
)
out_gds = globals().get("out_gds", "")
if not in_gds or not out_gds:
    raise SystemExit("Usage: klayout -b -zz -rd in_gds=... -rd frame_gds=... -rd out_gds=... -r merge_frame3.py")

ly = pya.Layout()
ly.read(in_gds)
ly3 = pya.Layout()
ly3.read(frame_gds)

top = ly.top_cells()[0]
top3 = ly3.top_cells()[0]

logo_src = ly3.cell("OS_SCL_logo$1")
if logo_src is not None:
    logo_dst = ly.cell("OS_SCL_logo$1")
    if logo_dst is None:
        logo_dst = ly.create_cell("OS_SCL_logo$1")
        logo_dst.copy_tree(logo_src)
    for inst in top3.each_inst():
        if inst.cell.name == "OS_SCL_logo$1":
            top.insert(pya.CellInstArray(logo_dst.cell_index(), inst.trans))
            print(f"Inserted OS_SCL_logo$1 at trans={inst.trans}")

li28_3 = ly3.find_layer(28, 0)
if li28_3 is not None:
    li28 = ly.layer(28, 0)
    if top.shapes(li28).size() == 0:
        for s in top3.shapes(li28_3).each():
            top.shapes(li28).insert(s)
        print(f"Copied {top3.shapes(li28_3).size()} top-level L28:0 prBoundary shape(s)")

li8_7_3 = ly3.find_layer(8, 7)
if li8_7_3 is not None:
    li8_7 = ly.layer(8, 7)
    for s in top3.shapes(li8_7_3).each():
        if s.is_text():
            top.shapes(li8_7).insert(s)
    print(f"Copied {top3.shapes(li8_7_3).size()} top-level L8:7 text(s)")

ly.write(out_gds)
print(f"Wrote merged padframe GDS: {out_gds}")
