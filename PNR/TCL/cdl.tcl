# Writes the routed design as a CDL netlist for LVS (same as ORFS scripts/cdl.tcl)
source [file join $::env(SCRIPTS_DIR) common.tcl]
load_stage 5_finish
write_cdl -include_fillers -masters [file join [env_get PLATFORM_DIR] cdl sky130hd.cdl] \
    [file join [env_get RESULTS_DIR] riscv_top.cdl]
puts "CDL written"
