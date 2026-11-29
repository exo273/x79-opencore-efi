# 7. Postinstalación: OpenCore 1.0.8 RELEASE

[English](../en/07-post-install.md) · [Índice](../../README.md)

> **Estado: Tahoe arranca; el selector no está resuelto.** Esta página describe la variante **activa en el USB OPENCORE**, no la EFI publicada: el `EFI/` del repositorio sigue en OpenCore 1.0.7 DEBUG. Con los binarios 1.0.8 RELEASE y los boot-args sin `-v`, Tahoe 26.7.3 arranca desde ese USB. El tema OpenCanopy GoldenGate **no se ve**: apareció el menú de texto de OpenCore con entradas numeradas. Tahoe arrancó bien; el selector gráfico no quedó validado.

## Lo que monté

- Binarios oficiales **OpenCore 1.0.8 RELEASE** (`BOOTx64.efi`, `OpenCore.efi`, `OpenRuntime.efi`, `OpenHfsPlus.efi`, `ResetNvramEntry.efi`, `ToggleSipEntry.efi`, `OpenShell.efi`) y `OpenCanopy.efi` del [mismo release](https://github.com/acidanthera/OpenCorePkg/releases/tag/1.0.8). SHA-256 del ZIP RELEASE: `2011e8b7216ecb2645d97ea710df965947edd406846e92050b9bc4190be6d27b` (coincide con el digest de GitHub y lo verifiqué tras descargar).
- Selector gráfico `PickerMode=External`, tema **`Acidanthera\GoldenGate`** de [OcBinaryData](https://github.com/acidanthera/OcBinaryData) (commit `640e7e9240938f2529e725351e1e1150dc3569db`): fondo predeterminado oscuro, iconos grises, fuentes y etiquetas oficiales. No añadí imagen de fondo ni audio. Menú siempre visible, 10 s de espera.
- Con `HideAuxiliary=true`, **Espacio** muestra Recovery, Reset NVRAM, Toggle SIP y OpenShell. Mantuve esas herramientas como recuperación; quité solo el diagnóstico `ControlMsrE2.efi` de la variante nueva.
- Quité **solo `-v`** de `boot-args`. Conservé `keepsyms=1`, `debug=0x100`, `npci=0x3000`, `-amfipassbeta` y todos los parches, kexts y SSDT necesarios. `ApplePanic=true` lo dejé como estaba; apagué `AppleDebug`, `SysReport` y la salida de depuración de OpenCore (`Target=0`). **Con esa combinación no hay log de OpenCore al archivo**: este arranque no dejó `opencore-*.txt`.
- Compatibilidad del esquema 1.0.8: `Mask` y `ReplaceMask` vacíos en los seis parches Tahoe y `HideVerbose=false` en todos los drivers; OpenCanopy como driver RELEASE. `ocvalidate` del release 1.0.8: **0 problemas**; `plutil -lint`: **OK**. La config activa y `config-tahoe-oc108-postinstall-prueba.plist` son idénticas.

## Arranque

Arranqué con el USB conectado: Tahoe 26.7.3 arrancó desde esta variante, con los boot-args sin `-v`. La máquina sigue con los 16 hilos y la RX 580 en Metal 2. No hice Reset NVRAM.

## Lo que sigue sin resolverse: el selector

Vi el **menú de texto numerado de OpenCore** en lugar del tema `Acidanthera\GoldenGate`. La config tenía `PickerMode=External` y `OpenCanopy.efi` habilitado, y los iconos y etiquetas estaban en su sitio. Encontré que había copiado `Font_1x.bin` y `Font_2x.bin` pero **faltaban** `Font_1x.png` y `Font_2x.png`, necesarias para el selector. Añadí ambas imágenes oficiales desde OcBinaryData al USB y comprobé su contenido con `cmp`; `ocvalidate` 1.0.8 sigue sin avisos. **Todavía no he reiniciado para probar este único cambio**, así que no afirmo que GoldenGate ya funcione. La variante RELEASE mantiene `Target=0` y no genera `opencore-*.txt` para diagnosticar el próximo arranque.

La EFI 1.0.8 activa sigue en `/Volumes/OPENCORE/EFI` y no la moví.

## Respaldo y vuelta atrás

1. **Respaldo completo** de la EFI 1.0.7 DEBUG funcional, con SHA-256 verificados, en `/Volumes/OPENCORE/respaldos/EFI-OC107-FUNCIONA-pre108-20261128-231829/`. El USB aún conserva `EFI/OC/config-tahoe-FUNCIONA-polaris-26V2.plist` y la variante de instalación. **Restaurar solo una config antigua no basta**: para volver a 1.0.7 hay que restaurar *toda* la carpeta `EFI/`, incluidos `BOOTx64.efi`, `OpenCore.efi` y drivers.
2. **CachyOS no está garantizado en OpenCanopy**: la EFI anterior no incluía `OpenLinuxBoot.efi`, y no pude montar la ESP del PM9A1 desde macOS para identificar el cargador Linux. Hasta probarlo, entra en CachyOS desde el menú de arranque de la BIOS. No añadí una entrada Linux inventada ni toqué su partición.
3. Si el selector o Tahoe no arranca, usa el menú de la BIOS para entrar a CachyOS, monta el USB y restaura íntegra la carpeta `EFI/` desde el respaldo anterior. Comprueba hashes antes de reiniciar; **no** intentes recuperar mezclando binarios 1.0.7 y 1.0.8.
4. En el USB, borra las configs de prueba antiguas solo después de verificar el arranque y mantén el respaldo funcional aparte.

## Publicación

En GitHub dejé OpenCore 1.0.7 DEBUG. La EFI 1.0.8 RELEASE está solo en el USB: Tahoe arrancó, pero el selector gráfico todavía no está comprobado. No hay binarios 1.0.8 ni recursos GoldenGate en esta rama.

> El repo del tema OcBinaryData no declara licencia en la API de GitHub; acredito y enlazo la fuente. No incorporaré al repo recursos que no sean necesarios para el selector elegido.
