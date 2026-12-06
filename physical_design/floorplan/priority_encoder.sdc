###############################################################################
# Created by write_sdc
# Fri Dec  4 11:00:46 2026
###############################################################################
current_design priority_encoder
###############################################################################
# Timing Constraints
###############################################################################
set_min_delay\
    -from [list [get_ports {in[0]}]\
           [get_ports {in[1]}]\
           [get_ports {in[2]}]\
           [get_ports {in[3]}]]\
    -to [list [get_ports {out[0]}]\
           [get_ports {out[1]}]\
           [get_ports {valid}]] 0.0000
set_max_delay\
    -from [list [get_ports {in[0]}]\
           [get_ports {in[1]}]\
           [get_ports {in[2]}]\
           [get_ports {in[3]}]]\
    -to [list [get_ports {out[0]}]\
           [get_ports {out[1]}]\
           [get_ports {valid}]] 15.0000
###############################################################################
# Environment
###############################################################################
set_load -pin_load 5.0000 [get_ports {valid}]
set_load -pin_load 5.0000 [get_ports {out[1]}]
set_load -pin_load 5.0000 [get_ports {out[0]}]
set_input_transition 0.5000 [get_ports {in[3]}]
set_input_transition 0.5000 [get_ports {in[2]}]
set_input_transition 0.5000 [get_ports {in[1]}]
set_input_transition 0.5000 [get_ports {in[0]}]
set_timing_derate -early 0.9500
set_timing_derate -late 1.0500
###############################################################################
# Design Rules
###############################################################################
set_max_fanout 10.0000 [current_design]
