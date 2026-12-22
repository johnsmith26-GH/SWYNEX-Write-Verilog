#!/bin/sh
# Run from the project folder: sh run.sh
set -e
mkdir -p results
iverilog -g2012 -Wall -o results/tb.out src/digital_controller.v tb/tb_digital_controller.v
vvp results/tb.out +VCD | tee results/normal.log
for n in missing empty violation; do
  vvp results/tb.out +CSV=data/synthetic-$n.csv | tee results/$n.log
done
iverilog -g2012 -o results/unk.out src/digital_controller.v tb/tb_unknown_inputs.v
vvp results/unk.out | tee results/unknown.log
if command -v yosys >/dev/null; then
  yosys -p "read_verilog src/digital_controller.v; synth -top digital_controller; check -assert; stat" > results/synthesis.log
fi
rm results/*.out
