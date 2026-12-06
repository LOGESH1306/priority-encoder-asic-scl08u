#!/usr/bin/env python3
"""Parse KLayout .lyrdb DRC database XML and output exact rule-by-rule summary."""
import sys
import xml.etree.ElementTree as ET

if len(sys.argv) < 2:
    raise SystemExit("Usage: parse_drc.py <final_drc.lyrdb> [out_summary.txt]")

lyrdb_path = sys.argv[1]
out_path = sys.argv[2] if len(sys.argv) > 2 else ""

tree = ET.parse(lyrdb_path)
root = tree.getroot()

categories = []
for cat in root.findall("./categories/category"):
    name_el = cat.find("name")
    desc_el = cat.find("description")
    categories.append((
        name_el.text.strip() if name_el is not None and name_el.text else "UNKNOWN",
        desc_el.text.strip() if desc_el is not None and desc_el.text else "",
    ))

items = root.findall("./items/item")
counts = {}
for item in items:
    cat_el = item.find("category")
    cname = cat_el.text.strip() if cat_el is not None and cat_el.text else "UNKNOWN"
    counts[cname] = counts.get(cname, 0) + 1

lines = [
    "=" * 80,
    f"DRC REPORT SUMMARY: {lyrdb_path}",
    "=" * 80,
    f"Total Categories Checked : {len(categories)}",
    f"Total Violations         : {len(items)}",
    f"DRC Status               : {'PASS (0 violations)' if len(items) == 0 else f'FAIL ({len(items)} violations)'}",
    "",
]
if counts:
    lines.append("Violations by Rule:")
    for k, v in sorted(counts.items()):
        lines.append(f"  {v:5d}  {k}")
else:
    lines.append("All checked DRC rules reported 0 violations.")

txt = "\n".join(lines) + "\n"
print(txt, end="")
if out_path:
    with open(out_path, "w") as f:
        f.write(txt)

sys.exit(0 if len(items) == 0 else 1)
