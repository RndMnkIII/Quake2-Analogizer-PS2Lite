# Quake II – Analogizer PS/2 Lite

Basado en openfpgaOS core 1.1.1 y Quake2 1.1.1 (ThinkElastic). Añade:

- Vídeo RGBS, 15 kHz 240p (la LCD de la Pocket sigue funcionando)
- Teclado y ratón PS/2 en el puerto SNAC del Analogizer
- Sin mandos SNAC, sin otros modos de vídeo, sin scandoubler

**Estado: compila y cumple timing a 90 MHz. PS/2 probado en hardware en un build anterior; la salida RGBS corregida está pendiente de prueba.**

| Semilla 9, Quartus 21.1.1 | Resultado |
|---|---|
| Reloj de CPU / GPU / SDRAM | 90 MHz (versión oficial: 95 MHz) |
| Peor slack de setup / hold | +0,200 ns / +0,054 ns |
| ALMs | 18.168 / 18.480 (98 %) |
| Bloques M10K | 306 / 308 (99 %) |

## Instalación
1. Abre la ejecución de Actions de este repositorio y descarga `Quake2-PS2Lite-90MHz-seed3-ok`.
2. Haz copia del core oficial de Quake II: este paquete lo **sustituye**. Los datos del juego no cambian.
3. Fusiona el artefacto en la raíz de la SD.
4. En el menú del core activa **Analogizer PS/2 Lite**.

## Compilación
Cada push compila la semilla 3 en GitHub Actions (unos 35 minutos). Cualquier cambio en el RTL
invalida la semilla: edita `matrix.seed` en `.github/workflows/build.yml` para probar varias.
El commit del submódulo de la CPU que fija openfpgaOS no está publicado; el workflow usa la punta
de su rama pública `openfpgaos-patches`, y el Makefile comprueba el netlist de la CPU por SHA-256.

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

## Limitaciones
- Reloj de CPU, GPU y memoria un 5 % más lento que en la versión oficial. A 95 MHz, 16 semillas no cumplieron timing (la mejor, -0,105 ns).
- El bitstream oficial de Quake II usa `BLEND_FLOW`, que no está en el código público: las superficies translúcidas van más lentas.
- El juego se compila sin optimización guiada por perfil; la velocidad puede diferir de la versión oficial.
- El teclado, ratón y mandos 3-4 del Dock no se pasan en esta compilación.
