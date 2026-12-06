# Purely combinational SDC constraints for priority_encoder with SCL 0.8um IO pads
# No clock exists in the RTL (no sequential elements).

set max_io_delay 15.0
if {[info exists ::env(MAX_COMB_DELAY)] && $::env(MAX_COMB_DELAY) ne ""} {
    set max_io_delay $::env(MAX_COMB_DELAY)
}

set_max_delay $max_io_delay -from [all_inputs] -to [all_outputs]
set_min_delay 0.0 -from [all_inputs] -to [all_outputs]

# Realistic chip bondpad input transitions (within cp8d_pads_*.lib table) & board load
set_input_transition 0.50 [all_inputs]
set_load 5.0 [all_outputs]

set_max_fanout 10 [current_design]
set_timing_derate -early 0.95
set_timing_derate -late 1.05
