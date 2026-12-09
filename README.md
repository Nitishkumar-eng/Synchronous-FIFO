# Synchronous FIFO

A single-clock Verilog queue with registered read data, synchronous active-high reset and explicit pointer wrap. The default stores eight 8-bit words. Set DATA_WIDTH ≥ 1 and DEPTH ≥ 2. Non-power-of-two depths are supported.

## Interface

On each rising edge, reset takes priority and clears occupancy, pointers and data_out. Otherwise a write captures data_in when wr_en and !full are high. An accepted read updates data_out after the edge. Without a read the output holds its value. Flags describe the current occupancy.

| Occupancy before edge | Both enables high | Occupancy after edge |
|---|---|---|
| Empty | Write only, no bypass | 1 |
| Partially full | Read oldest and append input | Unchanged |
| Full | Read only, input rejected | DEPTH − 1 |

## Reproduce the tests

Run from the repository root with Icarus Verilog and Make.

```sh
make test
make wave
gtkwave fifo.vcd
```

The bench drives on falling edges and checks registered results 1 ns after rising edges. A shift-register reference queue checks order, flags and output retention every cycle. Directed cases cover both boundaries, wraparound, simultaneous traffic and reset with queued data. Each depth then sees 2,000 randomized cycles and a final drain. Any mismatch terminates the simulation with a nonzero status.
