# Quake II – Analogizer PS/2 Lite

Based on openfpgaOS core 1.1.1 and Quake2 1.1.1 (ThinkElastic). Adds:

- RGBS video, 15 kHz 240p (the Pocket LCD keeps working)
- PS/2 keyboard and PS/2 mouse on the Analogizer SNAC port
- No SNAC game controllers, no other video modes, no scandoubler

**Status: simulated and syntax-checked only. Not synthesized and not tested on hardware.**

## Build
1. Create an empty GitHub repository, unzip there, then `git add -A -f`, commit and push.
2. The Actions workflow builds four seeds. Each summary shows resources and timing.
3. Download a `Quake2-PS2Lite-seedN-ok` artifact and merge it into the SD card root.
   It **replaces** the official Quake II core: back it up first. Game data is unchanged.
4. In the core menu enable **Analogizer PS/2 Lite**.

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

## Risks
- **It may not fit.** The stock os30 image uses about 97% of the logic and leaves about 9 M10K blocks; the 240p raster needs 8.
- The project targets Quartus 25.1; the workflow defaults to 21.1 (`quartus_image` input to change it).
- The official Quake II bitstream uses `BLEND_FLOW`, which is not in the public source. See-through surfaces will be slower.
- The game is built without profile-guided optimization, so it may differ in speed from the official release.
- Dock keyboard, mouse and controllers 3-4 are not passed through in this build.
