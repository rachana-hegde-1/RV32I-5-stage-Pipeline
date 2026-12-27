#!/bin/bash
# Usage:  ./run_pnr.sh floorplan | place | cts | all | route | finish | gds | backend
#   all     = floorplan + place + cts
#   backend = route + finish + gds
# Needs `openroad` on PATH. Each stage reads the previous stage's .odb from results/.
set -e
cd "$(dirname "${BASH_SOURCE[0]}")"
source ./config.sh
mkdir -p "$RESULTS_DIR" "$REPORTS_DIR" "$LOGS_DIR"

for f in "$TECH_LEF" "$SC_LEF" "$LIB_FILE"; do
  [ -f "$f" ] || { echo "missing platform file: $f  (run ./get_platform.sh or set PLATFORM_DIR)"; exit 1; }
done

run() {  # run <script-name> <log-name>
  [ -f "$SCRIPTS_DIR/$1" ] || { echo "missing $1"; exit 1; }
  openroad -no_splash -exit "$SCRIPTS_DIR/$1" 2>&1 | tee "$LOGS_DIR/$2.log"
  # openroad can exit 0 even after a Tcl error, so check the log as well
  if grep -q -E "^\[ERROR|Error:" "$LOGS_DIR/$2.log"; then echo ">>> $2 reported errors"; exit 1; fi
}

case "${1:-all}" in
  floorplan) [ -f "$NETLIST" ] || { echo "netlist not found: $NETLIST"; exit 1; }; run 01_floorplan.tcl 1_floorplan ;;
  place)     run 02_place.tcl 2_place ;;
  cts)       run 03_cts.tcl   3_cts ;;
  route)     run 04_route.tcl  4_route ;;
  finish)    run 05_finish.tcl 5_finish ;;
  gds)       bash ./06_gds.sh ;;
  all)       "$0" floorplan && "$0" place && "$0" cts ;;
  backend)   "$0" route && "$0" finish && "$0" gds ;;
  *) echo "usage: $0 floorplan|place|cts|all|route|finish|gds|backend"; exit 1 ;;
esac
