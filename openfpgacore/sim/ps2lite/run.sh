#!/bin/sh
set -e
cd "$(dirname "$0")"
P=../../src/fpga/targets/pocket/ps2lite
out=$(mktemp)
iverilog -g2012 -o "$out" tb_ps2lite.sv $P/ps2_km_apf.sv $P/ps2_mouse.sv
vvp "$out" | tee /dev/stderr | grep -q "ALL TESTS PASSED"

iverilog -g2012 -o "$out" tb_analog_phase.sv altsyncram_stub.v ../../src/fpga/targets/pocket/ps2lite/analog_ce_lock.v ../../src/fpga/targets/pocket/ps2lite/analog_csync.v ../../src/fpga/common/video_CRT_scanout_indexed_BRAM.v
for ph in 0 1; do
    for rst in 0 1 2 3; do
        vvp "$out" +PH=$ph +RST=$rst | tee /dev/stderr | grep -q "PHASE OK" || exit 1
    done
done
