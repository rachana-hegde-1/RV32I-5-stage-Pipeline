#!/bin/bash
# Fetch the SKY130 HD platform files used by the OpenROAD-flow-scripts (ORFS) reference
# flow into ./platform/sky130hd. Needed only if you do not already have an ORFS checkout.
# (If you do, skip this and set PLATFORM_DIR in config.sh to ORFS/flow/platforms/sky130hd.)
set -e
B=https://raw.githubusercontent.com/The-OpenROAD-Project/OpenROAD-flow-scripts/master/flow/platforms/sky130hd
D=platform/sky130hd
mkdir -p $D/lef $D/lib
for f in config.mk pdn.tcl tapcell.tcl setRC.tcl fastroute.tcl make_tracks.tcl global_connect.tcl \
         lef/sky130_fd_sc_hd.tlef lef/sky130_fd_sc_hd_merged.lef lib/sky130_fd_sc_hd__tt_025C_1v80.lib; do
  echo "fetching $f"; curl -fsSL -o $D/$f $B/$f
done
echo "done -> $D"
