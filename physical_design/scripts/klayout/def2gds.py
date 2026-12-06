#!/usr/bin/env python3
"""def2gds.py -- DEF -> GDS converter for KLayout batch mode."""
import os
import sys
import pya


def split_list(value):
    if not value:
        return []
    for sep in (",", ";"):
        value = value.replace(sep, " ")
    return [v.strip() for v in value.split() if v.strip()]


def get_var(name, default=""):
    return globals().get(name, default)


def die(msg):
    sys.stderr.write("ERROR: " + msg + "\n")
    sys.exit(1)


def check_files_exist(paths, label):
    missing = [p for p in paths if p and not os.path.isfile(p)]
    if missing:
        die(f"{label} not found:\n  " + "\n  ".join(missing))


in_def = get_var("in_def", "")
if not in_def:
    die("you must pass -rd in_def=<path/to/design.def>")
check_files_exist([in_def], "DEF file")

tech_lef = get_var("tech_lef", "")
cell_lefs = split_list(get_var("cell_lefs", ""))
in_gds_list = split_list(get_var("in_gds", ""))
layer_map = get_var("layer_map", "")
out_gds = get_var("out_gds", os.path.splitext(in_def)[0] + ".gds")
dbu_str = get_var("dbu", "")

check_files_exist([tech_lef], "Technology LEF")
check_files_exist(cell_lefs, "Cell LEF file")
check_files_exist(in_gds_list, "Cell GDS file")
if layer_map and not os.path.isfile(layer_map):
    sys.stderr.write(f"WARNING: layer map not found: {layer_map}\n")
    layer_map = ""

os.makedirs(os.path.dirname(os.path.abspath(out_gds)), exist_ok=True)

config = pya.LEFDEFReaderConfiguration()
config.read_lef_with_def = False
config.lef_files = [tech_lef] + cell_lefs
config.macro_resolution_mode = 2
config.macro_layout_files = in_gds_list
if layer_map:
    config.map_file = layer_map
if dbu_str:
    config.dbu = float(dbu_str)

options = pya.LoadLayoutOptions()
options.lefdef_config = config

layout = pya.Layout()
layout.read(in_def, options)
print(f"Top cell(s) after import: {[c.name for c in layout.top_cells()]}")
layout.write(out_gds)
print(f"Done. Wrote {out_gds}")
