# ===========================================================================
# Stage 5 - FINISH
#   filler cells -> power connections -> parasitic extraction -> final timing
#   -> write DEF / SDC / SPEF (the DEF is what 06_gds.sh turns into the GDS)
#   Reads results/4_route.odb, writes results/5_finish.odb/.def/.sdc/.spef
# ===========================================================================
source [file join $::env(SCRIPTS_DIR) common.tcl]
set P   [env_get PLATFORM_DIR]
set RPT [env_get REPORTS_DIR]
set RES [env_get RESULTS_DIR]

load_stage 4_route
source $P/setRC.tcl
set_propagated_clock [all_clocks]

# ---- 1. filler cells: close the gaps in every row ------------------------
# (same cells as the sky130hd platform's FILL_CELLS)
set fill_cells {
    sky130_fd_sc_hd__fill_1 sky130_fd_sc_hd__fill_2
    sky130_fd_sc_hd__fill_4 sky130_fd_sc_hd__fill_8
}
filler_placement $fill_cells
check_placement -verbose

# ---- 2. power connections for cells added after the floorplan ------------
# (CTS buffers, repair buffers, antenna diodes, fillers)
if { [catch { global_connect } gc_msg] } {
    puts "NOTE: global_connect did not run: $gc_msg"
}
report_design_area
report_cell_usage

# ---- 3. final parasitics: OpenRCX with the platform rules, else estimate -----
set rcx [file join $P rcx_patterns.rules]
set have_spef 0
if { [file exists $rcx] } {
    if { [catch {
        define_process_corner -ext_model_index 0 X
        if { [llength [info commands set_extraction_rules_file]] } {
            set_extraction_rules_file $rcx
            extract_parasitics
        } else {
            extract_parasitics -ext_model_file $rcx
        }
        write_spef [file join $RES 5_finish.spef]
        read_spef  [file join $RES 5_finish.spef]
    } rcx_msg] } {
        puts "NOTE: OpenRCX extraction failed ($rcx_msg); using estimated parasitics instead"
    } else {
        set have_spef 1
    }
} else {
    puts "NOTE: $rcx not found; using estimated parasitics instead"
}
if { !$have_spef } {
    estimate_parasitics -placement
}

# ---- 4. final timing + outputs ----------------------------------------------
report_bundle 5_finish

write_sdc [file join $RES 5_finish.sdc]
write_def [file join $RES 5_finish.def]    ;# input of the GDS step
save_stage 5_finish
puts "STAGE 5 (finish) DONE"
