# Vivado non-project batch build for Road to A
set root [file dirname [file dirname [file normalize [info script]]]]
cd $root
file mkdir build sim
set part "xc7a100tcsg324-1"

read_verilog [glob rtl/*.v]
read_xdc constraints/nexys_a7.xdc
synth_design -top top -part $part
opt_design
place_design
route_design
report_timing_summary -file sim/timing.rpt
write_bitstream -force build/top.bit
puts "BUILD DONE: $root/build/top.bit"
