#!/bin/bash
# Usage:  ./06_gds.sh        (run after ./run_pnr.sh finish)
# Turns results/5_finish.def into results/<top>.gds with KLayout's Python module:
#   1. generate a KLayout tech file (layer map + LEF list) from the platform template
#   2. read the routed DEF and merge in the standard-cell GDS
# Needs python3 with the klayout module, e.g.
#   sudo apt install -y python3-venv && python3 -m venv ~/klv && ~/klv/bin/pip install klayout
#   PYTHON=~/klv/bin/python ./06_gds.sh
set -e
set -o pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
source ./config.sh

TOP="${DESIGN_NAME:-riscv_top}"
PYTHON="${PYTHON:-python3}"
STD_GDS="${STD_CELL_GDS:-$PLATFORM_DIR/gds/sky130_fd_sc_hd.gds}"
LYT_TEMPLATE="${KLAYOUT_TECH_TEMPLATE:-$PLATFORM_DIR/sky130hd.lyt}"
DEF_FILE="$RESULTS_DIR/5_finish.def"
LYT="$RESULTS_DIR/klayout.lyt"
GDS_OUT="$RESULTS_DIR/$TOP.gds"
mkdir -p "$RESULTS_DIR" "$LOGS_DIR"

for f in "$DEF_FILE" "$STD_GDS" "$LYT_TEMPLATE" "$SCRIPTS_DIR/def2stream.py" "$SCRIPTS_DIR/generate_klayout_tech.py"; do
  [ -f "$f" ] || { echo "missing: $f  (platform files: run ./get_gds_files.sh; DEF: run ./run_pnr.sh finish)"; exit 1; }
done
"$PYTHON" -c "import pya" 2>/dev/null || {
  echo "the python module 'klayout' is not available in: $PYTHON"
  echo "  python3 -m venv ~/klv && ~/klv/bin/pip install klayout && PYTHON=~/klv/bin/python ./06_gds.sh"
  exit 1; }

"$PYTHON" "$SCRIPTS_DIR/generate_klayout_tech.py" \
    --template "$LYT_TEMPLATE" --output "$LYT" --lef-files "$TECH_LEF" "$SC_LEF"

"$PYTHON" "$SCRIPTS_DIR/def2stream.py" \
    --design-name "$TOP" --in-def "$DEF_FILE" --in-files "$STD_GDS" \
    --out-file "$GDS_OUT" --tech-file "$LYT" 2>&1 | tee "$LOGS_DIR/6_gds_merge.log"

# def2stream prints [ERROR] for a cell with no GDS and for orphan cells
if grep -q "^\[ERROR\]" "$LOGS_DIR/6_gds_merge.log"; then echo ">>> GDS merge reported errors"; exit 1; fi
[ -s "$GDS_OUT" ] || { echo ">>> $GDS_OUT was not written"; exit 1; }
echo "GDS written: $GDS_OUT ($(du -h "$GDS_OUT" | cut -f1))"
echo "view it:  klayout \"$GDS_OUT\" &"
