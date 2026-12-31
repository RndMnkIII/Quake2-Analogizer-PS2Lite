# Quake II – Analogizer PS/2 Lite (Analogue Pocket)

[Español](README.es.md)

> **This is a version with REDUCED Analogizer support.** It only exists to show how the game works with a **PS/2 keyboard and mouse**. It is not a full Analogizer port.

Core id: `RndMnkIII.Quake2-Analogizer-PS2Lite` · version 1.0.0 · [Download](https://github.com/RndMnkIII/Quake2-Analogizer-PS2Lite/releases/latest)

![Quake II on an Analogue Pocket with Analogizer, a Sony HR Trinitron monitor and a PS/2 keyboard and mouse](docs/setup.jpg)

*Analogue Pocket + Analogizer, RGBS to a Sony HR Trinitron monitor, PS/2 keyboard and mouse.*

## Thanks

All the credit for the core belongs to **ThinkElastic**, author of [openfpgaOS](https://github.com/openfpgaOS) and of its Quake II port for the Pocket. Thank you for making it and publishing the sources. This build also stands on [Yamagi Quake II](https://github.com/yquake2/yquake2) and on Quake II by id Software. Please do not report problems of this build to the original authors.

## What works and what does not

| Feature | |
|---|---|
| RGBS video, 15 kHz 240p (the Pocket LCD keeps working) | ✅ |
| PS/2 keyboard and mouse on the SNAC port | ✅ |
| NES / SNES / DB15 / NeoGeo gamepads | ❌ |
| RGsB, YPbPr, Y/C, VGA, scandoubler | ❌ |
| Dock keyboard, mouse, controllers 3-4 | ❌ |

## Install

1. **Back up your SD card.** This core has its own folder, but it shares `Assets/quake2/common/` with the official Quake II core and overwrites `os.bin`, `quake2.elf`, `quake2.ini`, `config.cfg` and `bank.ofsf` there. To go back, reinstall the official core.
2. Unzip the release into the root of the SD card (merge folders).
3. Copy your own `pak0.pak` (required; `pak1.pak` and `pak2.pak` optional) to `Assets/quake2/common/`. Game data is not included.
4. Start the core and, in the Pocket core menu, set **Analogizer PS/2 Lite** to **On**.

## Analogizer Toolbox

**You do not need to configure anything in Analogizer Toolbox (AnalogizerConfigurator).** This core does not read the Analogizer configuration file, so the video mode and SNAC controller chosen there have no effect on it. Video is always RGBS and the SNAC port is always keyboard + mouse. The only switch is **Analogizer PS/2 Lite** in the core menu. You do not need to delete your Toolbox settings: your other cores keep using them.

## Wiring

Same wiring as the Analogizer Amiga core. It needs the blue212 level converter.

| Signal | Cartridge pin |
|---|---|
| Keyboard CLK | pin30 |
| Keyboard DATA | bank0[7] |
| Mouse CLK | pin31 |
| Mouse DATA | bank0[5] |

## Controls

![Keyboard and mouse controls](docs/controls_en.png)

These are Quake II's classic default bindings. The game reads them from `default.cfg` inside your `pak0.pak`, so another edition of the data may differ. Check or change them in **Options → Customize Controls**. Arrows turn; `,` and `.` step sideways; the mouse always looks around. **The middle button (`MOUSE3`) has no action assigned:** pick one in that menu.

**Prefer WASD?** Rebind in that menu: forward W, back S, step left A, step right D.

The Pocket buttons keep working too. The Pause key and the mouse wheel are not supported.

## Limitations

- CPU, GPU and memory run at 90 MHz (official build: 95 MHz), about 5 % slower.
- The official bitstream uses `BLEND_FLOW`, which is not in the public source: see-through surfaces are slower.
- The game is built without profile-guided optimization.

## Build and source

The released binaries were built from commit `aefb369` with Quartus 21.1.1 (seed 3: setup +0.200 ns, hold +0.054 ns, 98 % ALMs, 306/308 M10K) and tested on hardware. GitHub Actions builds it; any RTL change needs a new seed sweep (`matrix.seed` in `.github/workflows/build.yml`). The CPU commit pinned upstream is not published, so the workflow uses the tip of the public `openfpgaos-patches` branch of VexiiRiscv.

Main changes: `openfpgacore/.../ps2lite/` (PS/2 and RGBS), `os30/core_top.v`, mouse support in `quake2/src/quake2/openfpga/input_of.c`, and a single menu option in `interact.json`.

## Licenses

Each component keeps its own license; see `LICENSE`, `NOTICE` and `LICENSES/` in `openfpgacore/` and `quake2/` (Apache-2.0, GPL, Analogue Pocket Framework and others). The bundled `bank.ofsf` sound bank is third-party sample data not covered by Apache-2.0.
