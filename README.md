# Synchronous FIFO – SystemVerilog Verification

A 16-bit wide, 8-deep synchronous FIFO verified with a class-based SystemVerilog testbench: constrained-random stimulus, a reference-model scoreboard, functional coverage, and SystemVerilog assertions. The RTL is the course FIFO from Kareem Waseem's *Digital Verification using SV & UVM*. I found and fixed the bugs marked `//bug N` in `FIFO.sv`.

## DUT

Flags and status outputs: `full`, `empty`, `almostfull`, `almostempty`, `wr_ack`, `overflow`, `underflow`. Data width and depth are interface parameters (`FIFO_WIDTH = 16`, `FIFO_DEPTH = 8`).

## Testbench architecture

| Component | File | Role |
|-----------|------|------|
| Interface | `RTL/FIFO_if.sv` | Signals and `DUT` / `tb` / `mon` modports |
| Transaction | `pkg_FIFO_transaction.sv` | Randomized `rst_n`, `wr_en`, `rd_en`, `data_in` with constraints |
| Stimulus | `FIFO_tb.sv` | Drives 1000 random transactions |
| Monitor | `RTL/FIFO_mon.sv` | Samples the interface after each transaction |
| Scoreboard | `pkg_FIFO_scoreboard.sv` | Reference model; compares `data_out` |
| Coverage | `pkg_FIFO_coverage.sv` | Covergroup with 9 coverpoints and a cross |
| Shared | `pkg_shared.sv` | Error and correct counters, events |
| Top | `RTL/FIFO_top.sv` | Instantiates DUT, TB and monitor |

Stimulus constraints: reset is low 10% of the time, `wr_en` is high 70% and `rd_en` 30%.

## Assertions

11 SVA properties are in `FIFO.sv` (compiled with `+define+SIM`): reset behaviour, write acknowledge, overflow, underflow, empty/full/almost-full/almost-empty flags, pointer wraparound (read and write), and pointer thresholds.

## Results

| Metric | Result |
|--------|--------|
| Assertion coverage | 100% (13 assertions) |
| Functional coverage | 100% (25/25 bins) |

Full reports are in `Synchronous FIFO/Coverage Reports/` (assertion, functional, and code coverage).

## Repository layout

```
Synchronous FIFO/
├── RTL/                  # FIFO, interface, monitor, top
├── Testbench/            # TB and class packages
├── Do file/run.do        # QuestaSim script
├── Coverage Reports/     # Assertion, functional, code coverage
└── Verification Plan/    # FIFO_Verification_Plan.xlsx
```

## Running

Requires QuestaSim. `run.do` compiles files from the working directory, so copy the sources from `RTL/` and `Testbench/` next to it, then:

```
vsim -do run.do
```

It compiles with `+cover +define+SIM`, runs to completion, and writes `assertion_report.txt`, `functional_coverage_report.txt` and `FIFO_top.ucdb`.
