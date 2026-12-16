# Run with: vivado -mode batch -source scripts/create_project.tcl
# Resolve paths relative to this script, independent of the caller's directory.
set project_root [file normalize [file join [file dirname [info script]] ..]]
set project_dir [file join $project_root build vivado]
set project_file [file join $project_dir and_gate.xpr]

# Refuse to overwrite an existing project. build.tcl reopens it instead.
if {[file exists $project_file]} {
    error "Project already exists: $project_file. Open it or run scripts/build.tcl."
}
create_project and_gate $project_dir -part xc7a100tcsg324-1
set_property target_language Verilog [current_project]
set_property simulator_language Verilog [current_project]
set_property target_simulator XSim [current_project]

add_files -fileset sources_1 [file join $project_root src and_gate.v]
add_files -fileset sim_1 [file join $project_root testbench and_gate_tb.v]
add_files -fileset constrs_1 [file join $project_root constraints nexys_a7.xdc]
set_property top and_gate [get_filesets sources_1]
set_property top and_gate_tb [get_filesets sim_1]
set_property xsim.simulate.runtime {100ns} [get_filesets sim_1]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1
puts "Project created: $project_file"
