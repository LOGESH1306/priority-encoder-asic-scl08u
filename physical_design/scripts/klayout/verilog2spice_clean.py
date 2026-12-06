#!/usr/bin/env python3
"""
Clean Verilog-to-SPICE/CDL translator for KLayout LVS.
Fixes duplicate power/ground pins in .SUBCKT header while preserving
unique floating nets (__UNCONN_<inst>_<pin>) for unconnected signal pins
such as spare ASPAD00 PADIN pins.
"""
import os
import re
import sys
from datetime import datetime

spi_files = []
ver_file = ""
out_file = ""
pos_pwr = "VDD"
neg_pwr = "GROUND"

i = 1
while i < len(sys.argv):
    if sys.argv[i] == "-spice":
        spi_files.append(sys.argv[i + 1]); i += 2
    elif sys.argv[i] == "-verilog":
        ver_file = sys.argv[i + 1]; i += 2
    elif sys.argv[i] == "-output":
        out_file = sys.argv[i + 1]; i += 2
    elif sys.argv[i] == "-pos_pwr":
        pos_pwr = sys.argv[i + 1]; i += 2
    elif sys.argv[i] == "-neg_pwr":
        neg_pwr = sys.argv[i + 1]; i += 2
    else:
        i += 1

assert spi_files and ver_file and out_file


def normalize_net_name(name):
    return re.sub(r"\s+\[", "[", name)


cells = []
cell_num = 0
subckt_on = False
spi_inc = ""

for spi_file in spi_files:
    spi_inc += os.path.basename(spi_file) + " "
    with open(spi_file, "r") as spifl:
        for line1 in spifl:
            words = line1.upper().rstrip("\r\n").strip().split()
            if words:
                if words[0].find("SUBCKT") == 1:
                    subckt_on = True
                    words.pop(0)
                    cells.append(words)
                elif subckt_on and words[0] == "+":
                    cells[cell_num].extend(words[1:])
                else:
                    subckt_on = False
                if words[0].find("ENDS") == 1:
                    cell_num += 1

subckt_pins = []
subckt_name = ""
inst_on = False
subckt_written = False
all_top_pins = []

with open(ver_file, "r") as verfl, open(out_file, "w") as outfl:
    outfl.write(f"*\n*  {out_file} : SPICE netlist translated from {ver_file}\n")
    outfl.write(f"*  Generated on {datetime.now()}\n*\n")
    outfl.write(f".INCLUDE {spi_inc.strip()}\n\n")

    for line1 in verfl:
        line_clean = line1.strip()
        if not line_clean or line_clean.startswith("//"):
            continue
        words = line_clean.upper().replace("(", " (").replace(")", ") ").replace(";", " ;").split()
        if words[0] == "MODULE":
            subckt_name = words[1]
            continue
        if words[0] in ["INPUT", "OUTPUT", "INOUT"]:
            bus_match = re.search(r"\[(\d+):(\d+)\]", line_clean)
            port_words = re.split(r"[\s,;]+", line_clean.upper())
            start_idx = 2 if bus_match else 1
            cleaned_ports = [p for p in port_words[start_idx:] if p and p not in ["WIRE", "REG"]]
            if bus_match:
                msb, lsb = int(bus_match.group(1)), int(bus_match.group(2))
                step = 1 if lsb <= msb else -1
                for p in cleaned_ports:
                    for idx in range(lsb, msb + step, step):
                        pin_name = f"{p}[{idx}]"
                        if pin_name not in subckt_pins:
                            subckt_pins.append(pin_name)
            else:
                for p in cleaned_ports:
                    if p not in (pos_pwr.upper(), neg_pwr.upper()) and p not in subckt_pins:
                        subckt_pins.append(p)
            continue

        if (not inst_on) and re.search(r"\(\s*\.", line1):
            if not subckt_written:
                all_top_pins = [neg_pwr.upper(), pos_pwr.upper()] + subckt_pins
                outfl.write(f".SUBCKT {subckt_name} " + " ".join(all_top_pins) + "\n\n")
                subckt_written = True
            inst_on = True
            subckt_type = words[0]
            instance_name = words[1] if words[1].startswith("X") else "X" + words[1]
            line2 = line1[line1.find("(") + 1 :]
        elif inst_on:
            line2 += line1

        if inst_on and ";" in line1:
            inst_on = False
            pins, nodes = [], []
            connections = re.findall(r"\.\s*(\w+)\s*\(\s*([^)]+)\s*\)", line2.upper())
            for p_name, n_name in connections:
                pins.append(p_name.strip())
                nodes.append(normalize_net_name(n_name.strip()))

            idx = 0
            while idx < len(cells) and subckt_type != cells[idx][0]:
                idx += 1
            if idx < len(cells):
                inst_line = instance_name
                for ref_pin in cells[idx][1:]:
                    if ref_pin in (pos_pwr.upper(), "VDD"):
                        inst_line += f" {pos_pwr.upper()}"
                    elif ref_pin in (neg_pwr.upper(), "VSS", "GROUND"):
                        inst_line += f" {neg_pwr.upper()}"
                    else:
                        try:
                            inst_line += " " + nodes[pins.index(ref_pin)]
                        except ValueError:
                            inst_line += f" __UNCONN_{instance_name}_{ref_pin}"
                outfl.write(inst_line + " " + subckt_type + "\n")

    outfl.write(f"\n.ENDS {subckt_name}\n")
print(f"Wrote clean CDL: {out_file} ({len(all_top_pins)} top pins)")
