# Program the Nexys A7 over JTAG with the generated bitstream
set root [file dirname [file dirname [file normalize [info script]]]]
cd $root
set bit "$root/build/top.bit"
if {![file exists $bit]} {
  error "Bitstream not found: $bit (run scripts/synth_checkpoint.tcl + impl_only.tcl first)"
}
open_hw_manager
connect_hw_server -quiet
set tgt [lindex [get_hw_targets] 0]
if {$tgt eq ""} {
  error "No hardware target found"
}
open_hw_target $tgt
set dev [lindex [get_hw_devices] 0]
current_hw_device $dev
refresh_hw_device $dev
set_property PROGRAM.FILE $bit $dev
program_hw_devices $dev
refresh_hw_device $dev
puts "PROGRAMMED: $bit"
exit
