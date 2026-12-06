#!/usr/bin/env python3
"""Parse a KLayout .lvsdb file and report circuit-by-circuit match/mismatch stats."""
import os
import sys
import pya

lvsdb_path = globals().get("lvsdb", "")
out_rpt = globals().get("out_rpt", "")
if not lvsdb_path:
    raise SystemExit("Usage: klayout -b -zz -rd lvsdb=... [-rd out_rpt=...] -r parse_lvsdb.py")

db = pya.LayoutVsSchematic()
db.read(lvsdb_path)
xref = db.xref()

lines = []
matched, nomatch, skipped = [], [], []
for cx in xref.each_circuit_pair():
    c1 = cx.first()
    c2 = cx.second()
    na = c1.name if c1 else "(none)"
    nb = c2.name if c2 else "(none)"
    st = cx.status()
    unm_nets = sum(1 for n in xref.each_net_pair(cx) if n.first() is None or n.second() is None)
    unm_devs = sum(1 for d in xref.each_device_pair(cx) if d.first() is None or d.second() is None)
    unm_pins = sum(1 for p in xref.each_pin_pair(cx) if p.first() is None or p.second() is None)
    unm_subs = sum(1 for s in xref.each_subcircuit_pair(cx) if s.first() is None or s.second() is None)
    info = (na, nb, st, unm_devs, unm_nets, unm_pins, unm_subs)
    if st != pya.NetlistCrossReference.Match or unm_devs or unm_nets or unm_pins or unm_subs:
        if st == pya.NetlistCrossReference.Skipped:
            skipped.append(info)
        else:
            nomatch.append(info)
            lines.append(f"  MISMATCH DETAIL [{na} vs {nb}]:")
            for d in xref.each_device_pair(cx):
                if d.first() is None or d.second() is None:
                    da, db_dev = d.first(), d.second()
                    lines.append(f"    unmatched device: lay={da.expanded_name() if da else None} ({da.device_class().name if da else ''}) vs sch={db_dev.expanded_name() if db_dev else None}")
            for n in xref.each_net_pair(cx):
                if n.first() is None or n.second() is None:
                    na_n, nb_n = n.first(), n.second()
                    lines.append(f"    unmatched net   : lay={na_n.expanded_name() if na_n else None} vs sch={nb_n.expanded_name() if nb_n else None}")
            for p in xref.each_pin_pair(cx):
                if p.first() is None or p.second() is None:
                    pa, pb = p.first(), p.second()
                    lines.append(f"    unmatched pin   : lay={pa.expanded_name() if pa else None} vs sch={pb.expanded_name() if pb else None}")
    else:
        matched.append(info)

lines.append(f"LVSDB: {lvsdb_path}")
lines.append(f"Matched={len(matched)}, Mismatched={len(nomatch)}, Skipped={len(skipped)}")
for m in nomatch:
    lines.append(f"  MISMATCH: {m[0]} vs {m[1]} status={m[2]} unm_devs={m[3]} unm_nets={m[4]} unm_pins={m[5]} unm_subs={m[6]}")
for s in skipped:
    lines.append(f"  SKIPPED : {s[0]} vs {s[1]} status={s[2]}")
for m in matched:
    lines.append(f"  MATCH   : {m[0]} vs {m[1]} status={m[2]} unm_devs={m[3]} unm_nets={m[4]} unm_pins={m[5]} unm_subs={m[6]}")

text = "\n".join(lines) + "\n"
print(text, end="")
if out_rpt:
    os.makedirs(os.path.dirname(os.path.abspath(out_rpt)), exist_ok=True)
    with open(out_rpt, "w") as f:
        f.write(text)
