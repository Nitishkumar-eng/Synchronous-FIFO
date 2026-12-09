export DESIGN_NAME = sync_fifo
export PLATFORM = nangate45
export VERILOG_FILES = /project/sync_fifo.v
export SDC_FILE = /project/physical/constraint.sdc
export CORE_UTILIZATION = 30
export PLACE_DENSITY_LB_ADDON = 0.20
export PDN_TCL = $(DESIGN_HOME)/nangate45/gcd/grid_strategy-M1-M4-M7.tcl
export SYNTH_REPEATABLE_BUILD = 1
