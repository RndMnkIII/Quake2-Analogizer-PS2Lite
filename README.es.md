# Quake II – Analogizer PS/2 Lite (Analogue Pocket)

[English](README.md)

> **Esta es una versión con soporte REDUCIDO de Analogizer.** Solo pretende mostrar cómo funciona el juego con **teclado y ratón PS/2**. No es un port completo de Analogizer.

Id del core: `RndMnkIII.Quake2-Analogizer-PS2Lite` · versión 1.0.0 · [Descargar](https://github.com/RndMnkIII/Quake2-Analogizer-PS2Lite/releases/latest)

![Quake II en una Analogue Pocket con Analogizer, un monitor Sony HR Trinitron y teclado y ratón PS/2](docs/setup.jpg)

*Analogue Pocket + Analogizer, RGBS a un monitor Sony HR Trinitron, teclado y ratón PS/2.*

## Agradecimientos

Todo el mérito del core es de **ThinkElastic**, autor de [openfpgaOS](https://github.com/openfpgaOS) y de su port de Quake II para la Pocket. Gracias por crearlo y publicar el código. Esta versión se apoya además en [Yamagi Quake II](https://github.com/yquake2/yquake2) y en Quake II de id Software. Por favor, no reportes a los autores originales los problemas de esta versión.

## Qué hace y qué no

| Función | |
|---|---|
| Vídeo RGBS, 15 kHz 240p (la LCD sigue funcionando) | ✅ |
| Teclado y ratón PS/2 en el puerto SNAC | ✅ |
| Mandos NES / SNES / DB15 / NeoGeo | ❌ |
| RGsB, YPbPr, Y/C, VGA, scandoubler | ❌ |
| Teclado, ratón y mandos 3-4 del Dock | ❌ |

## Instalación

1. **Haz copia de la SD.** Este core tiene su propia carpeta, pero comparte `Assets/quake2/common/` con el core oficial de Quake II y sobrescribe ahí `os.bin`, `quake2.elf`, `quake2.ini`, `config.cfg` y `bank.ofsf`. Para volver, reinstala el core oficial.
2. Descomprime el release en la raíz de la SD (fusionando carpetas).
3. Copia tu `pak0.pak` (obligatorio; `pak1.pak` y `pak2.pak` opcionales) en `Assets/quake2/common/`. Los datos del juego no se incluyen.
4. Arranca el core y, en el menú de la Pocket, pon **Analogizer PS/2 Lite** en **On**.

## Analogizer Toolbox

**No tienes que configurar nada en Analogizer Toolbox (AnalogizerConfigurator).** Este core no lee el archivo de configuración de Analogizer, así que el modo de vídeo y el mando SNAC elegidos allí no le afectan. El vídeo es siempre RGBS y el puerto SNAC es siempre teclado + ratón. El único interruptor es **Analogizer PS/2 Lite** en el menú del core. No borres tu configuración de Toolbox: tus otros cores la siguen usando.

## Conexión

Igual que el core Amiga de Analogizer. Necesita el conversor de niveles blue212.

| Señal | Pin de cartucho |
|---|---|
| Teclado CLK | pin30 |
| Teclado DATA | bank0[7] |
| Ratón CLK | pin31 |
| Ratón DATA | bank0[5] |

## Controles

![Controles de teclado y ratón](docs/controls_es.png)

Son los controles clásicos por defecto de Quake II. El juego los lee del `default.cfg` de tu `pak0.pak`, así que otra edición de los datos puede variar. Compruébalos o cámbialos en **Options → Customize Controls**. Las flechas giran; `,` y `.` dan pasos laterales; el ratón siempre mira. **El botón central (`MOUSE3`) no tiene ninguna acción asignada:** elígela en ese menú.

**¿Prefieres WASD?** Reasígnalo en ese menú: avanzar W, retroceder S, paso izquierdo A, paso derecho D.

Los botones de la Pocket también siguen funcionando. La tecla Pause y la rueda del ratón no están soportadas.

## Limitaciones

- CPU, GPU y memoria a 90 MHz (versión oficial: 95 MHz), un 5 % más lentos.
- El bitstream oficial usa `BLEND_FLOW`, que no está en el código público: las superficies translúcidas van más lentas.
- El juego se compila sin optimización guiada por perfil.

## Compilación y código

Los binarios publicados salen del commit `aefb369` con Quartus 21.1.1 (semilla 3: setup +0,200 ns, hold +0,054 ns, 98 % de ALMs, 306/308 M10K) y están probados en hardware. Los compila GitHub Actions; cualquier cambio de RTL exige probar semillas de nuevo (`matrix.seed` en `.github/workflows/build.yml`). El commit de la CPU fijado por el proyecto original no está publicado, así que se usa la punta de la rama pública `openfpgaos-patches` de VexiiRiscv.

Cambios principales: `openfpgacore/.../ps2lite/` (PS/2 y RGBS), `os30/core_top.v`, soporte de ratón en `quake2/src/quake2/openfpga/input_of.c` y una única opción de menú en `interact.json`.

## Licencias

Cada componente mantiene su licencia; consulta `LICENSE`, `NOTICE` y `LICENSES/` en `openfpgacore/` y `quake2/` (Apache-2.0, GPL, Analogue Pocket Framework y otras). El banco de sonido `bank.ofsf` incluido contiene muestras de terceros no cubiertas por Apache-2.0.
