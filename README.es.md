# Quake II – Analogizer PS/2 Lite

Basado en openfpgaOS core 1.1.1 y Quake2 1.1.1 (ThinkElastic). Añade:

- Vídeo RGBS, 15 kHz 240p (la LCD de la Pocket sigue funcionando)
- Teclado y ratón PS/2 en el puerto SNAC del Analogizer
- Sin mandos SNAC, sin otros modos de vídeo, sin scandoubler

**Estado: solo simulado y revisado sintácticamente. Sin sintetizar ni probar en hardware.**

## Compilación
1. Crea un repositorio vacío en GitHub, descomprime ahí, y haz `git add -A -f`, commit y push.
2. El workflow de Actions compila cuatro semillas. El resumen de cada una muestra recursos y timing.
3. Descarga un artefacto `Quake2-PS2Lite-seedN-ok` y fusiónalo en la raíz de la SD.
   **Sustituye** al core oficial de Quake II: haz copia antes. Los datos del juego no cambian.
4. En el menú del core activa **Analogizer PS/2 Lite**.

## Conexión (SNAC, igual que el core Amiga, con el conversor de niveles blue212)
| Señal | Pin de cartucho |
|---|---|
| Teclado CLK | pin30 |
| Teclado DATA | bank0[7] |
| Ratón CLK | pin31 |
| Ratón DATA | bank0[5] |

## Cambios
- `openfpgacore/src/fpga/targets/pocket/ps2lite/` (nuevo): receptores PS/2 y pines RGBS
- `.../os30/core_top.v`, `.../variants/os30.mk`, `.../ap_core.qsf`: opción `OS30_PS2LITE=1`
- `openfpgacore/sim/ps2lite/`: testbench
- `quake2/src/quake2/openfpga/input_of.c`: soporte de ratón (botones MOUSE1-3, `sensitivity`, `m_yaw`, `m_pitch`)
- `quake2/dist/.../interact.json`: un único interruptor de Analogizer

## Riesgos
- **Puede no caber.** La imagen os30 original usa cerca del 97% de la lógica y deja unos 9 bloques M10K; el raster 240p necesita 8.
- El proyecto apunta a Quartus 25.1; el workflow usa 21.1 por defecto (se cambia con `quartus_image`).
- El bitstream oficial de Quake II usa `BLEND_FLOW`, que no está en el código público. Las superficies translúcidas irán más lentas.
- El juego se compila sin optimización guiada por perfil; la velocidad puede diferir de la versión oficial.
- El teclado, ratón y mandos 3-4 del Dock no se pasan en esta compilación.
