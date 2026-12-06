#!/usr/bin/env python3
"""Repair Metal2 min-width (2.0 um) jogs/notches while preserving 1.4 um Metal2 spacing."""
import pya

in_gds = globals().get("in_gds", "")
out_gds = globals().get("out_gds", in_gds)
if not in_gds:
    raise SystemExit("Usage: klayout -b -zz -rd in_gds=<in.gds> -rd out_gds=<out.gds> -r repair_m2_width.py")

ly = pya.Layout()
ly.read(in_gds)
top = ly.top_cells()[0]
m2 = ly.layer(10, 0)


def snap5(v):
    return int(round(v / 5.0) * 5)


offsets = [(0, 0)]
for r in [200, 400, 600, 800, 1000]:
    for dx, dy in [(r, 0), (-r, 0), (0, r), (0, -r), (r, r), (r, -r), (-r, r), (-r, -r)]:
        offsets.append((dx, dy))

r_all = pya.Region(top.begin_shapes_rec(m2))
for pass_idx in range(6):
    w_viol = r_all.width_check(2000, False)
    w_cnt = w_viol.count()
    print(f"Pass {pass_idx}: M2 width (<2.0 um) violations = {w_cnt}")
    if w_cnt == 0:
        break
    added = 0
    for ep in w_viol.each():
        b = ep.bbox()
        inter = r_all.interacting(pya.Region(b.enlarged(2500)))
        orig_w_cnt = inter.width_check(2000, False).count()
        others = r_all - inter
        cx0 = (b.left + b.right) // 2
        cy0 = (b.bottom + b.top) // 2
        placed = False
        edge_cands = []
        for dx, dy in offsets:
            cx = snap5(cx0 + dx)
            cy = snap5(cy0 + dy)
            edge_cands.append(pya.Box(cx - 1005, cy - 1005, cx + 1005, cy + 1005))
        for x1 in (b.left, b.right - 2010, cx0 - 1005):
            for y1 in (b.bottom, b.top - 2010, cy0 - 1005):
                edge_cands.append(pya.Box(snap5(x1), snap5(y1), snap5(x1) + 2010, snap5(y1) + 2010))
        for safety_halo in (1450, 1395):
            for cand in edge_cands:
                if not cand.overlaps(b):
                    continue
                cand_r = pya.Region(cand)
                if not others.interacting(cand_r.sized(safety_halo)).is_empty():
                    continue
                if safety_halo < 1450:
                    near = others.interacting(cand_r.sized(1600))
                    if not (near + cand_r).isolated_check(1400, False).is_empty():
                        continue
                inter_new = (inter + cand_r).merge()
                if inter_new.width_check(2000, False).count() < orig_w_cnt:
                    top.shapes(m2).insert(cand)
                    r_all = (r_all + cand_r).merge()
                    added += 1
                    placed = True
                    break
            if placed:
                break
    print(f"  Added {added} M2 widening patches")
    if added == 0:
        break

ly.write(out_gds)
print(f"Wrote repaired GDS: {out_gds}")
