# 7. Postinstalación: OpenCore 1.0.8 RELEASE

[English](../en/07-post-install.md) · [Índice](../../README.md)

> **Estado: prueba de arranque pendiente.** Esta página describe la variante **activa en el USB OPENCORE**, no la EFI publicada en esta rama: el `EFI/` del repositorio permanece en OpenCore 1.0.7 DEBUG hasta comprobar que la nueva variante arranca. No copies a ciegas el `EFI/` del repo esperando 1.0.8.

## Cambios preparados

- Binarios oficiales **OpenCore 1.0.8 RELEASE** (`BOOTx64.efi`, `OpenCore.efi`, `OpenRuntime.efi`, `OpenHfsPlus.efi`, `ResetNvramEntry.efi`, `ToggleSipEntry.efi`, `OpenShell.efi`) y `OpenCanopy.efi` del [mismo release](https://github.com/acidanthera/OpenCorePkg/releases/tag/1.0.8). SHA-256 del ZIP RELEASE: `2011e8b7216ecb2645d97ea710df965947edd406846e92050b9bc4190be6d27b` (digest de GitHub y verificado tras descargar).
- Selector gráfico `PickerMode=External`, tema **`Acidanthera\GoldenGate`** de [OcBinaryData](https://github.com/acidanthera/OcBinaryData) (commit `640e7e9240938f2529e725351e1e1150dc3569db`): fondo predeterminado oscuro, iconos grises, fuentes y etiquetas oficiales. No se añadió imagen de fondo ni audio. Menú siempre visible, 10 s de espera.
- `HideAuxiliary=true`: **Espacio** muestra Recovery, Reset NVRAM, Toggle SIP y OpenShell. Se mantuvieron esas herramientas como recuperación; se retiró solo el diagnóstico `ControlMsrE2.efi` de la variante nueva.
- Se quitó **solo `-v`** de `boot-args`. Se conservaron `keepsyms=1`, `debug=0x100`, `npci=0x3000`, `-amfipassbeta` y todos los parches, kexts y SSDT necesarios. `ApplePanic=true` se conserva; se apagaron `AppleDebug`, `SysReport` y la salida de depuración de OpenCore (`Target=0`). **No hay registro de OpenCore al archivo para diagnosticar un fallo de esta variante silenciosa**; usar la EFI de respaldo si hay problemas.
- Compatibilidad del esquema 1.0.8: `Mask` y `ReplaceMask` vacíos en los seis parches Tahoe y `HideVerbose=false` en todos los drivers; OpenCanopy se añadió como driver RELEASE. `ocvalidate` del release 1.0.8: **0 problemas**; `plutil -lint`: **OK**. La config activa y `config-tahoe-oc108-postinstall-prueba.plist` son idénticas.

## Seguridad y prueba

1. **Respaldo completo** de la EFI 1.0.7 DEBUG funcional, con SHA-256 verificados, en `OPENCORE/respaldos/EFI-OC107-FUNCIONA-pre108-20261128-231829/`. El USB aún conserva `EFI/OC/config-tahoe-FUNCIONA-polaris-26V2.plist` y la variante de instalación. **Restaurar solo una config antigua no basta**: para volver a 1.0.7 hay que restaurar *toda* la carpeta `EFI/`, incluidos `BOOTx64.efi`, `OpenCore.efi` y drivers.
2. Reinicia **con el USB conectado**. Comprueba que el selector gráfico muestra macOS y que la entrada arranca Tahoe; luego verifica `sw_vers`, `system_profiler SPDisplaysDataType` (RX 580, Metal 2) y los 16 hilos. No hagas Reset NVRAM para esta prueba.
3. **CachyOS no está garantizado en OpenCanopy**: la EFI anterior no incluía `OpenLinuxBoot.efi`, y no se pudo montar la ESP del PM9A1 desde macOS para identificar el cargador Linux. Hasta probarlo, entra en CachyOS desde el menú de arranque de la BIOS. No se añadió una entrada Linux inventada ni se tocó su partición.
4. Si el selector o Tahoe no arranca, utiliza el menú de la BIOS para entrar a CachyOS, monta el USB y restaura íntegra la carpeta `EFI/` desde el respaldo anterior. Comprueba hashes antes de reiniciar; **no** intentes recuperar mezclando binarios 1.0.7 y 1.0.8.
5. Tras confirmar el arranque, publicar la EFI nueva anonimizada en la rama `tahoe` y retirar allí los archivos no referenciados por la config. En el USB, borrar las configs de prueba antiguas solo después de verificar el nuevo arranque y mantener el respaldo funcional aparte.

> El repo del tema OcBinaryData no declara licencia en la API de GitHub; se acredita y enlaza la fuente. No se incorporarán al repo recursos que no sean necesarios para el selector elegido.
