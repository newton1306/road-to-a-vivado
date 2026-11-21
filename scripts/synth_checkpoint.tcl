# Phase 1: Synthesis Only (low-memory checkpoint flow)
set_param general.maxThreads 1
set root [file dirname [file dirname [file normalize [info script]]]]
cd $root
file mkdir build sim

create_project -in_memory -part xc7a100tcsg324-1
read_verilog [glob rtl/*.v]
read_mem [glob rtl/*.mem]
read_xdc constraints/nexys_a7.xdc

synth_design -top top -part xc7a100tcsg324-1 -directive RuntimeOptimized -flatten_hierarchy none
write_checkpoint -force build/post_synth.dcp
report_utilization -file sim/synth_util.rpt
close_project
puts "PHASE 1 SYNTH DONE: $root/build/post_synth.dcp"
exit
