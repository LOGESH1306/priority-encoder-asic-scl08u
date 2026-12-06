#!/usr/bin/env python3
"""Create an isolated non-official diagnostic GDS copy inside RUN_FINAL_2X2/results/verification/diag_respin/
extending vendor IPAD00 layer 36/0 respin box from x=147700 to x=149350."""
import os
import pya

in_gds = globals().get("in_gds", "")
out_gds = globals().get("out_gds", "")
if not in_gds or not out_gds:
    raise SystemExit("Usage: klayout -b -zz -rd in_gds=... -rd out_gds=... -r make_diag_chip_gds.py")

os.makedirs(os.path.dirname(os.path.abspath(out_gds)), exist_ok=True)
ly = pya.Layout()
ly.read(in_gds)
li36 = ly.find_layer(36, 0)
assert li36 is not None

for cname in ("IPAD00", "IPSH00"):
    c = ly.cell(cname)
    if c is None:
        continue
    new_shapes = []
    modified = 0
    for s in c.shapes(li36).each():
        if s.is_box():
            b = s.box
            if b.left == 141850 and b.right == 147700:
                new_shapes.append(pya.Box(b.left, b.bottom, 149350, b.top))
                modified += 1
                continue
        new_shapes.append(s.box if s.is_box() else s.polygon)
    assert modified == 1, f"Expected 1 respin box to modify in {cname}, got {modified}"
    c.shapes(li36).clear()
    for sh in new_shapes:
        c.shapes(li36).insert(sh)
    print(f"Updated {cname} layer 36/0 box (x: 141850..147700 -> 141850..149350) in isolated diagnostic copy")

ly.write(out_gds)
print("Wrote isolated diagnostic GDS:", out_gds)
