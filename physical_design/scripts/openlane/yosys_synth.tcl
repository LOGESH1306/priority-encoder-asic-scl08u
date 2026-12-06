# Delay-oriented Yosys synthesis for priority_encoder (RUN_FINAL_2X2)
set design_dir "/labroot/OpenLane/designs/project_scl_cp8d/priority_encoder"
set run_dir    "$design_dir/RUN_FINAL_2X2"
set top_name   "priority_encoder"

set pdk_base "$::env(PDK_ROOT)/$::env(PDK)"
set lib_core_max "$run_dir/config/cp8d_core_max_synth.lib"
set lib_core_typ "$pdk_base/libs.ref/digital_cp8d/lib/cp8d_core_typ.lib"
set lib_pads_max "$pdk_base/libs.ref/digital_cp8d/lib/cp8d_pads_max.lib"
set lib_pads_typ "$pdk_base/libs.ref/digital_cp8d/lib/cp8d_pads_typ.lib"

set synth_res "$run_dir/results/synthesis"
set synth_rpt "$run_dir/reports/synthesis"
file mkdir $synth_res
file mkdir $synth_rpt

yosys read_liberty -lib $lib_core_max
yosys read_liberty -lib $lib_pads_max
yosys read_verilog "$run_dir/src/priority_encoder_core.v"
yosys read_verilog "$run_dir/src/priority_encoder_io.v"
yosys hierarchy -check -top $top_name
yosys proc
yosys flatten
yosys opt
yosys techmap
yosys opt

# Combinational delay-oriented ABC mapping (10 ns core delay target)
yosys abc -D 10000 -liberty $lib_core_max
yosys opt
yosys clean

# Tie-cell insertion
yosys setundef -zero
yosys hilomap -hicell VDDCON TIEHI -locell VSSCON TIELO
yosys opt_clean

yosys tee -o "$synth_rpt/1-synthesis.chk.rpt" check
yosys tee -o "$synth_rpt/1-synthesis.stat.rpt" stat -liberty $lib_core_typ -liberty $lib_pads_typ
yosys tee -o "$synth_rpt/1-synthesis.ltp.rpt" ltp

yosys write_verilog "$synth_res/${top_name}_sys.v"
yosys write_verilog -noattr "$synth_res/${top_name}.nl.v"
