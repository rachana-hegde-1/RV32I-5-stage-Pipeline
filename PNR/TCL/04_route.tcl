# ===========================================================================
# Stage 4 - ROUTING
#   global route -> antenna fix -> detailed route -> antenna fix -> checks
#   Reads results/3_cts.odb, writes results/4_route.odb (+ 4_route.v netlist).
#   The command order follows OpenROAD-flow-scripts (global_route.tcl and
#   detail_route.tcl) for sky130hd.
# ===========================================================================
source [file join $::env(SCRIPTS_DIR) common.tcl]
set P   [env_get PLATFORM_DIR]
set RPT [env_get REPORTS_DIR]
set RES [env_get RESULTS_DIR]

load_stage 3_cts
source $P/setRC.tcl
source $P/fastroute.tcl             ;# signals met1-met5, clock met3-met5, layer adjustment 0.2

set_propagated_clock [all_clocks]   ;# the clock tree is real from CTS onwards

# ---- 1. global routing: decides roughly where every wire goes ------------
# If it stops on congestion: lower CORE_UTILIZATION in the floorplan, or (last
# resort) add -allow_congestion to this command and to both repair_antennas below.
# ---- 0. nets the router refuses: power/ground-typed nets that are not special nets ----
# Synthesis can leave a constant net (e.g. u_regfile/zero_) typed GROUND/POWER in the
# database. TritonRoute stops with DRT-0305 on those unless they are special nets.
# Real VDD/VSS grids from the PDN are special and are left alone. Anything else that is
# typed POWER/GROUND is printed (with its connections) and retyped to SIGNAL so it routes.
if { [catch {
    set blk [ord::get_db_block]
    foreach n [$blk getNets] {
        set st [$n getSigType]
        if { ($st eq "GROUND" || $st eq "POWER") && ![$n isSpecial] } {
            set conns {}
            foreach it [$n getITerms] {
                lappend conns "[[$it getInst] getName]/[[$it getMTerm] getName]"
            }
            puts "NOTE: retyping [$n getName] ($st, not special) to SIGNAL; connections: [lrange $conns 0 7]"
            $n setSigType SIGNAL
        }
    }
} fix_msg] } {
    puts "NOTE: net-type check skipped: $fix_msg"
}

if { [llength [info commands pin_access]] } { pin_access }
global_route -congestion_iterations 30 \
    -congestion_report_file [file join $RPT 4_congestion.rpt] \
    -verbose
estimate_parasitics -global_routing
report_bundle 4_post_grt

# ---- 2. antenna repair on the global route (inserts diode cells) ---------
repair_antennas -iterations 5
check_antennas -report_file [file join $RPT 4_grt_antennas.rpt]

# ---- 3. detailed routing: real wires on real tracks, DRC-clean -----------
detailed_route -output_drc  [file join $RPT 4_route_drc.rpt] \
               -output_maze [file join $RES 4_maze.log] \
               -verbose 1

# repair_antennas re-runs detailed_route by itself whenever it adds diodes
repair_antennas -iterations 5
check_antennas -report_file [file join $RPT 4_drt_antennas.rpt]

# ---- 4. checks ------------------------------------------------------------
set drc_rpt [file join $RPT 4_route_drc.rpt]
if { [file exists $drc_rpt] } {
    set fh [open $drc_rpt r]
    set drc_text [read $fh]
    close $fh
    set n_drc [regexp -all {violation type:} $drc_text]
    puts "DETAILED ROUTE: $n_drc DRC violation(s), report file is [file size $drc_rpt] bytes (0 bytes = clean)"
    if { $n_drc > 0 } {
        puts "WARNING: routing left $n_drc DRC violation(s); open 4_route_drc.rpt in the GUI before going on"
    }
} else {
    puts "WARNING: no DRC report was written at $drc_rpt"
}
report_design_area

write_verilog [file join $RES 4_route.v]   ;# post-route netlist (no filler cells yet) for gate-level simulation
save_stage 4_route
puts "STAGE 4 (routing) DONE"