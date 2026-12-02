#!/bin/sh
set -eu

cd "$(dirname "$0")/.."
iverilog -g2012 -s alu_tb -o simulation/alu_sim rtl/alu.sv testbench/alu_tb.sv
vvp simulation/alu_sim
