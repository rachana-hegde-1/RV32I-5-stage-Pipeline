#!/bin/bash
# Usage:  ./get_gds_files.sh
# Downloads the two sky130hd platform files the GDS step needs, if you don't have them yet:
#   gds/sky130_fd_sc_hd.gds   (standard-cell layouts, ~4 MB)
#   sky130hd.lyt              (KLayout technology template)
# They come from OpenROAD-flow-scripts, the same source as the rest of your platform files.
set -e
cd "$(dirname "${BASH_SOURCE[0]}")"
source ./config.sh
BASE=https://raw.githubusercontent.com/The-OpenROAD-Project/OpenROAD-flow-scripts/master/flow/platforms/sky130hd
mkdir -p "$PLATFORM_DIR/gds"
[ -f "$PLATFORM_DIR/gds/sky130_fd_sc_hd.gds" ] || curl -fL -o "$PLATFORM_DIR/gds/sky130_fd_sc_hd.gds" "$BASE/gds/sky130_fd_sc_hd.gds"
[ -f "$PLATFORM_DIR/sky130hd.lyt" ]            || curl -fL -o "$PLATFORM_DIR/sky130hd.lyt"            "$BASE/sky130hd.lyt"
ls -la "$PLATFORM_DIR/gds/sky130_fd_sc_hd.gds" "$PLATFORM_DIR/sky130hd.lyt"
