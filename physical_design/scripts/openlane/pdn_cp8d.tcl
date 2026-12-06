# Phase 7: OpenROAD Power Distribution Network (PDN) + Pad-Ring Abutment (RUN_FINAL_2X2)
set design_dir "/labroot/OpenLane/designs/project_scl_cp8d/priority_encoder"
set run_dir    "$design_dir/RUN_FINAL_2X2"
set design_name "priority_encoder"
set pdk_base "$::env(PDK_ROOT)/$::env(PDK)"

read_liberty "$pdk_base/libs.ref/digital_cp8d/lib/cp8d_core_typ.lib"
read_liberty "$pdk_base/libs.ref/digital_cp8d/lib/cp8d_pads_typ.lib"

read_lef "$pdk_base/libs.tech/openlane/digital_cp8d/lef/tech_cp8d.lef"
read_lef "$run_dir/config/core_cp8d_fixed.lef"
read_lef "$run_dir/config/pads_cp8d_fixed.lef"
read_lef "$run_dir/config/corner_cp8d_fixed.lef"

read_def "$run_dir/results/floorplan/${design_name}.def"

add_global_connection -net VDD -pin_pattern VDD -power
add_global_connection -net GROUND -pin_pattern GROUND -ground
global_connect

set_voltage_domain -name CORE -power VDD -ground GROUND
define_pdn_grid -name "Core_1" -voltage_domain CORE -pins "metal2"
set_pdnsim_net_voltage -net VDD -voltage 5.0
set_pdnsim_net_voltage -net GROUND -voltage 0.0

add_pdn_stripe -grid "Core_1" -layer metal1 -width 7.0 -followpins -extend_to_core_ring
add_pdn_ring -grid "Core_1" -layer {"metal1" "metal2"} -widths "30 30" -spacings "5 5" -core_offsets "30 30" -connect_to_pads -connect_to_pad_layers {"metal2"}
add_pdn_connect -grid "Core_1" -layers {"metal1" "metal2"}
pdngen

proc add_snet_rect {snet layer x1 y1 x2 y2 {shape "RING"}} {
    set sw [odb::dbSWire_create $snet ROUTED]
    set tech [[ord::get_db] getTech]
    set l [$tech findLayer $layer]
    odb::dbSBox_create $sw $l $x1 $y1 $x2 $y2 $shape
}

set block [ord::get_db_block]
set die [$block getDieArea]
set dx [$die xMax]
set dy [$die yMax]
set vdd_net [$block findNet VDD]
set gnd_net [$block findNet GROUND]

# Outer GROUND metal1 ring (width = 48.7 um)
add_snet_rect $gnd_net metal1 0 0 $dx 48700 RING
add_snet_rect $gnd_net metal1 0 [expr {$dy - 48700}] $dx $dy RING
add_snet_rect $gnd_net metal1 0 0 48700 $dy RING
add_snet_rect $gnd_net metal1 [expr {$dx - 48700}] 0 $dx $dy RING

# Inner VDD metal1 ring (width = 90.7 um, aligned to pad y=0..90.7um)
add_snet_rect $vdd_net metal1 214200 214200 [expr {$dx - 214200}] 304900 RING
add_snet_rect $vdd_net metal1 214200 [expr {$dy - 304900}] [expr {$dx - 214200}] [expr {$dy - 214200}] RING
add_snet_rect $vdd_net metal1 214200 214200 304900 [expr {$dy - 214200}] RING
add_snet_rect $vdd_net metal1 [expr {$dx - 304900}] 214200 [expr {$dx - 214200}] [expr {$dy - 214200}] RING

# Explicit West/East PVDD01 & PVSS01 pad-to-core-ring straps (frame2mmx2mm has power pads on W/E only)
proc add_snet_via {snet via_master x y {shape "STRIPE"}} {
    set sw [odb::dbSWire_create $snet ROUTED]
    odb::dbSBox_create $sw $via_master $x $y $shape
}

set ring_via [$block findVia "M2_M1_2_10_3000_3000"]
if {$ring_via eq "NULL"} {
    error "Via M2_M1_2_10_3000_3000 not found in block!"
}

# West PVDD01 (y=700..851.2) -> abuts VDD followpin & core-ring via at y=836.550 (x=408.1..438.1)
add_snet_rect $vdd_net metal1 250000 833050 438100 840050 STRIPE

# East PVDD01 (y=1050..1201.2) -> abuts VDD followpin & core-ring via at y=1090.050 (x=1564.9..1594.9)
add_snet_rect $vdd_net metal1 1564900 1086550 1750000 1093550 STRIPE

# West PVSS01 (y=1050..1201.2, GROUND metal2 y=1109.65..1170.95) -> GROUND followpin & core-ring via at y=1115.400
add_snet_rect $gnd_net metal2 280000 1111900 350000 1118900 STRIPE
add_snet_via  $gnd_net $ring_via 335000 1115400 STRIPE
add_snet_rect $gnd_net metal1 320000 1111900 473100 1118900 STRIPE

# East PVSS01 (y=700..851.2, GROUND metal2 y=759.65..820.95) -> GROUND followpin & core-ring via at y=811.200
add_snet_rect $gnd_net metal2 1650000 807700 1710000 814700 STRIPE
add_snet_via  $gnd_net $ring_via 1665000 811200 STRIPE
add_snet_rect $gnd_net metal1 1529900 807700 1680000 814700 STRIPE

write_def "$run_dir/results/floorplan/${design_name}_pdn.def"
write_db  "$run_dir/results/floorplan/${design_name}_pdn.odb"
puts "PDN generation + pad-ring abutment completed."
