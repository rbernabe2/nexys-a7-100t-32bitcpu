#!/bin/sh
set -eu

iverilog -g2012 -o and_gate_sim and_gate.sv and_gate_tb.sv
vvp and_gate_sim
