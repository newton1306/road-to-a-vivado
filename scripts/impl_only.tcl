# Phase 2: Implement, Bitstream & Reports (fresh Vivado process)
set_param general.maxThreads 1
set root [file dirname [file dirname [file normalize [info script]]]]
cd $root
file mkdir build sim

open_checkpoint build/post_synth.dcp
opt_design
place_design
route_design
report_timing_summary -file sim/timing.rpt
report_utilization -file sim/impl_util.rpt
write_bitstream -force build/top.bit
close_project
puts "PHASE 2 IMPL DONE: $root/build/top.bit"
exit
