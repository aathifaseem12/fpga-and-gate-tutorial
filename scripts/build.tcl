# Creates or reopens the project, then synthesizes, implements and writes .bit.
set project_root [file normalize [file join [file dirname [info script]] ..]]
set project_file [file join $project_root build vivado and_gate.xpr]
if {[file exists $project_file]} {
    open_project $project_file
} else {
    source [file join $project_root scripts create_project.tcl]
}
if {[get_property PART [current_project]] ne "xc7a100tcsg324-1"} {
    error "Unexpected FPGA part; expected xc7a100tcsg324-1"
}
set_property top and_gate [get_filesets sources_1]
set_property top and_gate_tb [get_filesets sim_1]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

# Rebuild the generated runs so an old bitstream cannot appear successful.
reset_run synth_1
launch_runs synth_1 -jobs 2
wait_on_run synth_1
if {[get_property STATUS [get_runs synth_1]] ne "synth_design Complete!"} {
    error "Synthesis failed: [get_property STATUS [get_runs synth_1]]"
}
launch_runs impl_1 -to_step write_bitstream -jobs 2
wait_on_run impl_1
if {[get_property STATUS [get_runs impl_1]] ne "write_bitstream Complete!"} {
    error "Implementation/bitstream failed: [get_property STATUS [get_runs impl_1]]"
}

set report_dir [file join $project_root build reports]
file mkdir $report_dir
open_run impl_1
report_utilization -file [file join $report_dir utilization.rpt]
report_io -file [file join $report_dir io.rpt]
report_drc -file [file join $report_dir drc.rpt]
report_timing_summary -file [file join $report_dir timing_summary.rpt]
set bit_file [file join [get_property DIRECTORY [get_runs impl_1]] and_gate.bit]
if {![file exists $bit_file] || [file size $bit_file] == 0} {
    error "Bitstream missing or empty: $bit_file"
}
puts "BUILD SUCCESS: $bit_file"
close_project
