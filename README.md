# ![Synchronous FIFO · 6,000 random test cycles](docs/overview.svg)

[![CI status](https://github.com/Nitishkumar-eng/Synchronous-FIFO/actions/workflows/physical.yml/badge.svg?branch=main)](https://github.com/Nitishkumar-eng/Synchronous-FIFO/actions/workflows/physical.yml) [![MIT](https://img.shields.io/badge/license-MIT-087f70)](LICENSE)

**[How does the queue wrap at a depth of five?](#interface)**  
[RTL to GDSII](#rtl-to-gdsii) · [Run locally](#reproduce-the-tests) · [Engineering portfolio](https://github.com/Nitishkumar-eng)

A single-clock Verilog queue with registered read data, synchronous active-high reset and explicit pointer wrap. The default stores eight 8-bit words. Set DATA_WIDTH ≥ 1 and DEPTH ≥ 2. Non-power-of-two depths are supported.

[Interface](#interface) · [RTL to GDSII](#rtl-to-gdsii) · [Physical scripts](physical/) · [Releases](https://github.com/Nitishkumar-eng/Synchronous-FIFO/releases)

| Verification | Details |
|---|---|
| [Run locally](#reproduce-the-tests) | `make test` after setup |
| Regression | 6,000 randomized cycles across depths 2, 5 and 8. |
| Scope | The default 8 × 8 layout uses Nangate45 with a 5 ns target clock. |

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

## RTL to GDSII

Run `bash physical/run.sh` with Docker on Linux or open the [GitHub Actions runs](../../actions/workflows/physical.yml). The workflow runs the testbench first. OpenROAD Flow Scripts then synthesizes the default FIFO, creates the floorplan and power grid, places cells, builds the clock tree, routes and exports the layout.

The [constraints](physical/constraint.sdc) target a 5 ns clock with 0.1 ns uncertainty and 0.5 ns input and output delays. The [floorplan](physical/config.mk) targets 30% core utilization using the Nangate45 educational library and the small-block power grid. These are design inputs. Check the final timing report and routing violations before drawing conclusions.

Download **fifo-nangate45** from a successful run. Open `results/nangate45/sync_fifo/base/6_final.gds` in KLayout. The archive also includes DEF, netlist, constraints, logs and reports. Local outputs are under build/. For reproducibility, set ORFS_IMAGE to the exact digest recorded in image.txt and use a fresh build directory. This educational flow does not establish foundry signoff.
