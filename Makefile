.PHONY: test wave
test:
	@set -e; for depth in 2 5 8; do \
	  iverilog -g2012 -s tb_sync_fifo -Ptb_sync_fifo.DEPTH=$$depth -o sim.vvp sync_fifo.v tb_sync_fifo.v; \
	  vvp sim.vvp; \
	done
wave:
	iverilog -g2012 -s tb_sync_fifo -o sim.vvp sync_fifo.v tb_sync_fifo.v
	vvp sim.vvp +dump
