# Verification (`verification/`)

Exhaustive functional, formal equivalence, and post-layout SDF timing verification using **Icarus Verilog (`iverilog` / `vvp`)**, **Yosys `$equiv`**, and **Verilator 5.050**.

## Files

- [`testbench/tb_priority_encoder.v`](testbench/tb_priority_encoder.v): Self-checking testbench executing all `16` truth-table vectors (`0000`..`1111`) plus `8` reverse/multi-bit priority stress vectors (`24` checks total). Supports optional `-DPOST_LAYOUT_SDF` `$sdf_annotate`.
- [`testbench/reference_outputs.txt`](testbench/reference_outputs.txt): Golden `16`-row truth table reference.
- [`simulation/sim_pre_run.log`](simulation/sim_pre_run.log): Pre-layout RTL simulation (`24/24` PASS, `0` errors).
- [`simulation/sim_syn_run.log`](simulation/sim_syn_run.log): Post-synthesis gate-level simulation (`24/24` PASS, `0` errors).
- [`simulation/sim_post_run.log`](simulation/sim_post_run.log): Post-layout SDF back-annotated simulation (`24/24` PASS, `0` errors).
- [`simulation/formal_equiv_synth.log`](simulation/formal_equiv_synth.log): Yosys RTL-vs-synthesized formal equivalence proof (`3/3` `$equiv` outputs proved equivalent).
- [`simulation/verilator_lint_core.log`](simulation/verilator_lint_core.log) & [`simulation/iverilog_lint.log`](simulation/iverilog_lint.log): RTL lint logs.
