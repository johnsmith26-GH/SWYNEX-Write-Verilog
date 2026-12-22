# SWYNEX Task 02: Write Verilog

A small synthesizable controller for a simulated (fictional) practice case.

`output_y = ~reset & enable & input_a & input_b`

![waveform](docs/waveform.png)

## Files
| Path | Purpose |
|---|---|
| src/digital_controller.v | Design (output) |
| tb/ | Self-checking testbenches |
| data/practice-data.csv, data-dictionary.csv | Supplied inputs, unchanged |
| data/synthetic-*.csv | SYNTHETIC negative-test inputs created for this task |
| data/validation-results.csv | Completed validation record |
| results/ | Simulation logs, waveform, synthesis log |

## Setup and run
Tools used: Icarus Verilog 12.0, Yosys 0.33, Python with matplotlib (plot only).

    sudo apt-get install iverilog yosys
    sh run.sh
    python3 docs/plot.py

## Workflow (original to output)
1. Read the 16 supplied rows: output is 1 only in T08 (reset=0, enable=a=b=1).
2. No preceding task output was used; the baseline was reconstructed from the supplied data.
3. Wrote the rule as one continuous assignment.
4. Simulated all rows, then synthetic missing, empty and invalid inputs.
5. Synthesized with Yosys: 3 generic cells, 0 memories, 0 processes, 0 check problems.

## Assumptions and decisions
- reset is active high and overrides all other inputs.
- The design is combinational: the data has no clock or time-dependent behaviour.
- All signals are 1-bit, and the only valid values are 0 and 1.
- Missing or invalid CSV fields are rejected by the testbench, never replaced.

## Validation
| Test | Expected | Observed | Result |
|---|---|---|---|
| T01 practice rows | 16 match | 16 match | PASS |
| T02 missing / empty | rejected / no data | rejected / no data | PASS |
| T03 values other than 0/1 | 2 rejected | 2 rejected | PASS |
| T04 undriven / unknown (extra) | x, x, 0 | x, x, 0 | PASS |

## Limitations
- Input checking exists only in the testbench; hardware cannot detect a "missing" value.
- x/z behaviour is a simulation model, not real silicon behaviour.
- No clock, registers or input synchronisers; outputs may glitch while inputs change.
- Generic synthesis only: no FPGA/ASIC timing, area or power analysis, no hardware test.
- The testbench assumes simple CSV lines (no quotes or spaces, under 256 characters).
