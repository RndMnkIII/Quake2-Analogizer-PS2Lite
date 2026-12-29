# Quake II – Analogizer PS/2 Lite

Based on openfpgaOS core 1.1.1 and Quake2 1.1.1 (ThinkElastic). Adds:

- RGBS video, 15 kHz 240p (the Pocket LCD keeps working)
- PS/2 keyboard and PS/2 mouse on the Analogizer SNAC port
- No SNAC game controllers, no other video modes, no scandoubler

**Status: builds and meets timing at 90 MHz. PS/2 tested on hardware in an earlier build; the fixed RGBS output is pending a test.**

| Seed 9, Quartus 21.1.1 | Result |
|---|---|
| CPU / GPU / SDRAM clock | 90 MHz (official build: 95 MHz) |
| Worst setup / hold slack | +0.200 ns / +0.054 ns |
| ALMs | 18,168 / 18,480 (98 %) |
| M10K blocks | 306 / 308 (99 %) |

## Install
1. Open the Actions run of this repository and download `Quake2-PS2Lite-90MHz-seed3-ok`.
2. Back up the official Quake II core: this package **replaces** it. Game data is unchanged.
3. Merge the artifact into the SD card root.
4. In the core menu enable **Analogizer PS/2 Lite**.

## Build
Every push builds seed 3 in GitHub Actions (about 35 minutes). Any RTL change invalidates the
seed: edit `matrix.seed` in `.github/workflows/build.yml` to try several.
The CPU submodule commit pinned by openfpgaOS is not published; the workflow uses the tip of
its public `openfpgaos-patches` branch, and the Makefile checks the CPU netlist by SHA-256.

## Wiring (SNAC, same as the Amiga core, needs the blue212 level converter)
| Signal | Cartridge pin |
|---|---|
| Keyboard CLK | pin30 |
| Keyboard DATA | bank0[7] |
| Mouse CLK | pin31 |
| Mouse DATA | bank0[5] |

## Changes
- `openfpgacore/src/fpga/targets/pocket/ps2lite/` (new): PS/2 receivers and RGBS pins
- `.../os30/core_top.v`, `.../variants/os30.mk`, `.../ap_core.qsf`: option `OS30_PS2LITE=1`
- `openfpgacore/sim/ps2lite/`: testbench
- `quake2/src/quake2/openfpga/input_of.c`: mouse support (buttons MOUSE1-3, `sensitivity`, `m_yaw`, `m_pitch`)
- `quake2/dist/.../interact.json`: a single Analogizer toggle

## Limitations
- About 5 % slower CPU, GPU and memory clock than the official build. At 95 MHz, 16 seeds missed timing (best -0.105 ns).
- The official Quake II bitstream uses `BLEND_FLOW`, which is not in the public source: see-through surfaces are slower.
- The game is built without profile-guided optimization, so speed may differ from the official release.
- Dock keyboard, mouse and controllers 3-4 are not passed through in this build.
