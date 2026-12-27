# ---------------------------------------------------------------------------
# Single place to change every OpenROAD parameter.  Sourced by run_pnr.sh.
# Everything here is exported so the Tcl scripts read it with $::env(NAME).
# ---------------------------------------------------------------------------
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ---- design -------------------------------------------------------------
export DESIGN_NAME=riscv_top
# Gate-level netlist delivered by the Yosys teammates (must contain sky130_fd_sc_hd__* cells only)
export NETLIST=${NETLIST:-$HERE/../results/riscv_top_netlist.v}
export SDC_FILE=${SDC_FILE:-$HERE/constraints.sdc}
export CLK_PERIOD_NS=${CLK_PERIOD_NS:-10.0}     # 10 ns = the 100 MHz clock used in the testbenches

# ---- platform (SKY130 HD) -----------------------------------------------
export PLATFORM_DIR=${PLATFORM_DIR:-$HERE/platform/sky130hd}
export TECH_LEF=$PLATFORM_DIR/lef/sky130_fd_sc_hd.tlef
export SC_LEF=$PLATFORM_DIR/lef/sky130_fd_sc_hd_merged.lef
export LIB_FILE=$PLATFORM_DIR/lib/sky130_fd_sc_hd__tt_025C_1v80.lib
export PLACE_SITE=unithd
export TAP_CELL_NAME=sky130_fd_sc_hd__tapvpwrvgnd_1
export IO_PLACER_H=met3
export IO_PLACER_V=met2
export MIN_ROUTING_LAYER=met1
export MAX_ROUTING_LAYER=met5
export MIN_CLK_ROUTING_LAYER=met3

# ---- floorplan ----------------------------------------------------------
export CORE_UTILIZATION=${CORE_UTILIZATION:-40}  # % of core filled by cells; 4k flops + mux trees -> keep it low
export CORE_ASPECT_RATIO=${CORE_ASPECT_RATIO:-1} # height / width
export CORE_MARGIN=${CORE_MARGIN:-10}            # um between core and die edge (room for the power ring/pins)

# ---- placement ----------------------------------------------------------
export PLACE_DENSITY=${PLACE_DENSITY:-0.60}      # must be >= utilization/100

# ---- clock tree ---------------------------------------------------------
export CTS_ROOT_BUF=sky130_fd_sc_hd__clkbuf_16
export CTS_BUF_LIST="sky130_fd_sc_hd__clkbuf_4 sky130_fd_sc_hd__clkbuf_8 sky130_fd_sc_hd__clkbuf_16"

# ---- output folders -----------------------------------------------------
export RESULTS_DIR=$HERE/results
export REPORTS_DIR=$HERE/reports
export LOGS_DIR=$HERE/logs
export SCRIPTS_DIR=$HERE/scripts
