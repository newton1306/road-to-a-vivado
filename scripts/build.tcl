# Vivado non-project batch build for Road to A (Nexys A7-100T)
set_param general.maxThreads 1
set root [file dirname [file dirname [file normalize [info script]]]]
cd $root
file mkdir build sim
set part "xc7a100tcsg324-1"

read_verilog [glob rtl/*.v]
read_mem [glob rtl/*.mem]
read_xdc constraints/nexys_a7.xdc
synth_design -top top -part $part -directive RuntimeOptimized -flatten_hierarchy none
opt_design
place_design
route_design
report_timing_summary -file sim/timing.rpt
report_utilization -file sim/impl_util.rpt
write_bitstream -force build/top.bit
puts "BUILD DONE: $root/build/top.bit"
