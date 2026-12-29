#!/bin/sh
set -e
cd "$(dirname "$0")"
P=../../src/fpga/targets/pocket/ps2lite
out=$(mktemp)
iverilog -g2012 -o "$out" tb_ps2lite.sv $P/ps2_km_apf.sv $P/ps2_mouse.sv
vvp "$out" | tee /dev/stderr | grep -q "ALL TESTS PASSED"
