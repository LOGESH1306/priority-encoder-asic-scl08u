# ==============================================================================
# IO Pad Ring Placement Script — priority_encoder (Official frame3mmx3mm, 3000x3000 um)
# ==============================================================================
# Aligns all 28 pads (7 signal pads + 17 spare ASPAD00 + 2 PVDD01 + 2 PVSS01)
# to the exact coordinates and orientations of official PDK frame3mmx3mm.gds:
#   - 7 pads per side, 350.000 um nominal pitch
#   - South (MX):
#       in[0..3] (IPAD00) at 350.950, 700.950, 1050.950, 1400.950
#       spares (ASPAD00)  at 1750.950, 2100.950, 2450.950
#   - North (R0):
#       out[0..1], valid (OTPD02) at 350.950, 700.950, 1050.950
#       spares (ASPAD00)          at 1400.950, 1750.950, 2100.950, 2450.950
#   - West:
#       R90   at (0, loc):   350.950 (ASPAD00), 700.950 (ASPAD00), 1050.000 (PVDD01), 1400.950 (ASPAD00)
#       MYR90 at (0, loc):  1750.000 (PVSS01), 2106.850 (ASPAD00), 2456.850 (ASPAD00)
#   - East:
#       MXR90 at (dx-304.9, loc):  350.950 (ASPAD00), 700.950 (ASPAD00), 1050.000 (PVSS01), 1400.950 (ASPAD00)
#       R270  at (dx-304.9, loc): 1750.000 (PVDD01), 2106.850 (ASPAD00), 2456.850 (ASPAD00)
# ==============================================================================

set block [ord::get_db_block]
set die [$block getDieArea]
set dx [$die xMax]
set dy [$die yMax]
set pad_h 304900

proc place_frame3_pad {block inst_name master_name orient x_um y_um} {
    set dbu 1000
    set x [expr {int(round($x_um * $dbu))}]
    set y [expr {int(round($y_um * $dbu))}]
    set inst [$block findInst $inst_name]
    if {$inst eq "NULL"} {
        set m [[ord::get_db] findMaster $master_name]
        if {$m eq "NULL"} {
            error "Master '$master_name' not found for pad '$inst_name'"
        }
        set inst [odb::dbInst_create $block $m $inst_name]
    }
    $inst setOrient $orient
    $inst setLocation $x $y
    $inst setPlacementStatus FIRM
}

set dy_um [expr {$dy / 1000.0}]
set dx_um [expr {$dx / 1000.0}]
set n_y   [expr {$dy_um - 304.900}]
set e_x   [expr {$dx_um - 304.900}]

# 1. South Side (7 pads: in[3:0] IPAD00 + 3 spare ASPAD00, orient=MX)
place_frame3_pad $block u_pad_in_0 IPAD00  MX  350.950 0.0
place_frame3_pad $block u_pad_in_1 IPAD00  MX  700.950 0.0
place_frame3_pad $block u_pad_in_2 IPAD00  MX 1050.950 0.0
place_frame3_pad $block u_pad_in_3 IPAD00  MX 1400.950 0.0
place_frame3_pad $block u_spare_s4 ASPAD00 MX 1750.950 0.0
place_frame3_pad $block u_spare_s5 ASPAD00 MX 2100.950 0.0
place_frame3_pad $block u_spare_s6 ASPAD00 MX 2450.950 0.0

# 2. North Side (7 pads: out[1:0], valid OTPD02 + 4 spare ASPAD00, orient=R0)
place_frame3_pad $block u_pad_out_0 OTPD02  R0  350.950 $n_y
place_frame3_pad $block u_pad_out_1 OTPD02  R0  700.950 $n_y
place_frame3_pad $block u_pad_valid OTPD02  R0 1050.950 $n_y
place_frame3_pad $block u_spare_n3  ASPAD00 R0 1400.950 $n_y
place_frame3_pad $block u_spare_n4  ASPAD00 R0 1750.950 $n_y
place_frame3_pad $block u_spare_n5  ASPAD00 R0 2100.950 $n_y
place_frame3_pad $block u_spare_n6  ASPAD00 R0 2450.950 $n_y

# 3. West Side (7 pads: 5 spare ASPAD00 + PVDD01 + PVSS01)
place_frame3_pad $block u_spare_w0 ASPAD00 R90   0.0  350.950
place_frame3_pad $block u_spare_w1 ASPAD00 R90   0.0  700.950
place_frame3_pad $block u_vdd_w    PVDD01  R90   0.0 1050.000
place_frame3_pad $block u_spare_w3 ASPAD00 R90   0.0 1400.950
place_frame3_pad $block u_vss_w    PVSS01  MYR90 0.0 1750.000
place_frame3_pad $block u_spare_w5 ASPAD00 MYR90 0.0 2106.850
place_frame3_pad $block u_spare_w6 ASPAD00 MYR90 0.0 2456.850

# 4. East Side (7 pads: 5 spare ASPAD00 + PVSS01 + PVDD01)
place_frame3_pad $block u_spare_e0 ASPAD00 MXR90 $e_x  350.950
place_frame3_pad $block u_spare_e1 ASPAD00 MXR90 $e_x  700.950
place_frame3_pad $block u_vss_e    PVSS01  MXR90 $e_x 1050.000
place_frame3_pad $block u_spare_e3 ASPAD00 MXR90 $e_x 1400.950
place_frame3_pad $block u_vdd_e    PVDD01  R270  $e_x 1750.000
place_frame3_pad $block u_spare_e5 ASPAD00 R270  $e_x 2106.850
place_frame3_pad $block u_spare_e6 ASPAD00 R270  $e_x 2456.850

# 5. Place all 7 top-level signal BTERMs inside each IO pad's actual PAD/PADIN metal2 bondpad center
set placed_pins 0
foreach bt [$block getBTerms] {
    set bn [$bt getName]
    set net [$bt getNet]
    if {$net eq "NULL"} { continue }
    foreach it [$net getITerms] {
        set mterm [$it getMTerm]
        set mpin_name [$mterm getName]
        if {$mpin_name eq "PADIN" || $mpin_name eq "PAD"} {
            set inst [$it getInst]
            set master [$inst getMaster]
            set W [$master getWidth]
            set H [$master getHeight]
            set ibox [$inst getBBox]
            set orient [$inst getOrient]
            set best_area 0
            set lcx [expr {$W / 2.0}]
            set lcy [expr {$H / 2.0}]
            foreach mpin [$mterm getMPins] {
                foreach geom [$mpin getGeometry] {
                    set lyr [[$geom getTechLayer] getName]
                    if {$lyr eq "metal2"} {
                        set area [expr {double([$geom xMax] - [$geom xMin]) * double([$geom yMax] - [$geom yMin])}]
                        if {$area > $best_area} {
                            set best_area $area
                            set lcx [expr {([$geom xMin] + [$geom xMax]) / 2.0}]
                            set lcy [expr {([$geom yMin] + [$geom yMax]) / 2.0}]
                        }
                    }
                }
            }
            if {$orient eq "R0"} {
                set gx [expr {[$ibox xMin] + $lcx}]
                set gy [expr {[$ibox yMin] + $lcy}]
            } elseif {$orient eq "R180"} {
                set gx [expr {[$ibox xMin] + ($W - $lcx)}]
                set gy [expr {[$ibox yMin] + ($H - $lcy)}]
            } elseif {$orient eq "R90"} {
                set gx [expr {[$ibox xMin] + ($H - $lcy)}]
                set gy [expr {[$ibox yMin] + $lcx}]
            } elseif {$orient eq "R270"} {
                set gx [expr {[$ibox xMin] + $lcy}]
                set gy [expr {[$ibox yMin] + ($W - $lcx)}]
            } elseif {$orient eq "MX"} {
                set gx [expr {[$ibox xMin] + $lcx}]
                set gy [expr {[$ibox yMin] + ($H - $lcy)}]
            } elseif {$orient eq "MY"} {
                set gx [expr {[$ibox xMin] + ($W - $lcx)}]
                set gy [expr {[$ibox yMin] + $lcy}]
            } elseif {$orient eq "MXR90"} {
                set gx [expr {[$ibox xMin] + $lcy}]
                set gy [expr {[$ibox yMin] + $lcx}]
            } elseif {$orient eq "MYR90"} {
                set gx [expr {[$ibox xMin] + ($H - $lcy)}]
                set gy [expr {[$ibox yMin] + ($W - $lcx)}]
            } else {
                set gx [expr {([$ibox xMin] + [$ibox xMax]) / 2.0}]
                set gy [expr {([$ibox yMin] + [$ibox yMax]) / 2.0}]
            }
            set cxu [expr {$gx / 1000.0}]
            set cyu [expr {$gy / 1000.0}]
            place_pin -pin_name $bn -layer metal2 -location [list $cxu $cyu] -pin_size {4 4}
            incr placed_pins
            break
        }
    }
}
puts "FRAME3X3 IO Ring Placement Summary: 7 Signal Pads, 17 Spare ASPAD00, 2 PVDD01, 2 PVSS01, $placed_pins BTERMs placed."
