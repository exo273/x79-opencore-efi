# 7. Postinstalación: OpenCore 1.0.8, el PM9A1 entero e iCloud

[English](../en/07-post-install.md) · [Índice](../../README.md)

En mi X79, Tahoe 26.7.3 arranca **sin el USB** desde la ESP del Samsung PM9A1 con OpenCore 1.0.8 RELEASE. Vi el selector GoldenGate con iconos, confirmé 16 hilos y la RX 580 con Metal 2. La `config.plist` del repositorio está anonimizada: no sirve para arrancar sin generar serial, MLB, UUID y ROM propios.

## De DEBUG a RELEASE

Descargué el [ZIP oficial OpenCore 1.0.8 RELEASE](https://github.com/acidanthera/OpenCorePkg/releases/tag/1.0.8) (SHA-256 `2011e8b7216ecb2645d97ea710df965947edd406846e92050b9bc4190be6d27b`) y usé sus `BOOTx64.efi`, `OpenCore.efi`, `OpenRuntime.efi`, `OpenHfsPlus.efi`, `ResetNvramEntry.efi`, `ToggleSipEntry.efi`, `OpenShell.efi` y `OpenCanopy.efi`. Para el selector elegí `Acidanthera\GoldenGate` de [OcBinaryData](https://github.com/acidanthera/OcBinaryData), commit `640e7e9240938f2529e725351e1e1150dc3569db`, con fondo predeterminado oscuro, sin audio ni fondo añadido.

Configuré `PickerMode=External`, `ShowPicker=true`, 10 segundos de espera y `HideAuxiliary=true`. Con Espacio puedo mostrar Recovery y las herramientas auxiliares; no he probado cada herramienta por separado. Quité `-v` de `boot-args`, mantuve los parches y kexts de Tahoe, desactivé `AppleDebug`, `SysReport` y el log de OpenCore a archivo (`Target=0`), y conservé `ApplePanic=true`. Para ajustarme al esquema 1.0.8 añadí `Mask` y `ReplaceMask` vacíos a los seis parches Tahoe y `HideVerbose=false` a los drivers. Retiré solo `ControlMsrE2.efi`, una herramienta diagnóstica. `ocvalidate` 1.0.8 terminó sin problemas y `plutil -lint` dio OK.

El primer arranque con 1.0.8 llegó a Tahoe, pero mostró el **menú de texto numerado**. Había copiado `Font_1x.bin` y `Font_2x.bin`, pero olvidé `Font_1x.png` y `Font_2x.png`. Añadí esas imágenes oficiales y comprobé sus hashes. En el siguiente arranque apareció **GoldenGate con iconos**. La EFI publicada incluye los cuatro archivos de fuente.

## Tahoe en todo el PM9A1, sin CachyOS

Al principio dejé CachyOS en el PM9A1 y añadí una entrada `macOS Tahoe (OpenCore)` a su systemd-boot, sin tocar su `EFI/BOOT/BOOTX64.EFI`. Cuando Tahoe quedó estable, decidí usar todo el disco para macOS.

**El problema.** CachyOS (130 GiB) estaba **antes** del APFS (106,5 GiB), y `diskutil apfs resizeContainer` solo crece hacia el espacio que hay **detrás**. Borrar Linux no habría servido de nada.

**Lo que hice**, desde la ISO live de CachyOS (Ventoy) y con el script [`docs/scripts/mover-apfs.sh`](../scripts/mover-apfs.sh):

1. Identifiqué las particiones por PARTUUID y comprobé modelo, sectores y que nada del NVMe estuviera montado. Primero lo ejecuté sin `--ejecutar`, que solo comprueba.
2. Guardé en el RAIDZ1 `Aphelion` (importado en Linux) la GPT, la ESP y una imagen `zstd` del APFS, y verifiqué la imagen con SHA-256.
3. Copié el APFS sector a sector al inicio del hueco de Linux. Cabe entero (106,5 < 130 GiB) y no pisa el original. Verifiqué la copia con SHA-256.
4. Rehíce la GPT con `sgdisk`: borré Linux y el APFS viejo y creé una sola partición APFS al inicio **con el mismo PARTUUID**, para que nada cambiara para OpenCore ni para macOS.

Tahoe arrancó desde la copia. Después amplié el contenedor:

```bash
sudo diskutil apfs resizeContainer disk2 0
```

Quedó en 253,9 GB; `diskutil verifyVolume` no encontró problemas. No reinstalé nada: el parche Polaris, los ajustes y los datos siguen igual.

## OpenCore directo, sin systemd-boot

Con Linux fuera, sustituí `EFI/BOOT/BOOTX64.EFI` (era systemd-boot 262.2) por el `BOOTx64.efi` de **OpenCore 1.0.8**, y borré `EFI/systemd`, `EFI/Linux`, `loader/` y los kernels de CachyOS. La ESP quedó con `EFI/APPLE`, `EFI/BOOT` y `EFI/OC` (13 MB). Antes respaldé la ESP entera y verifiqué el respaldo con SHA-256.

En la config cambié `LauncherOption` de `Disabled` a `Full`: OpenCore crea su propia entrada en el firmware y la mantiene primera. `BOOTX64.EFI` queda como ruta de respaldo si el firmware la pierde.

El selector mostraba además una entrada **"NO NAME"**: era la propia ESP, por ese `BOOTX64.EFI`. La oculté con `EFI/BOOT/.contentVisibility`, que contiene solo `Disabled` (sin salto de línea), el mecanismo que documenta OpenCore. Ahora el selector muestra solo `macOS`; Recovery y el resto siguen con Espacio.

## iCloud e iServices

Revisé lo que piden iCloud, iMessage y FaceTime en un Mac sin T2:

| Requisito | Estado |
|---|---|
| SMBIOS `MacPro7,1` con serial, MLB y UUID propios | ✅ La `system-id` que entrega OpenCore es la de la config |
| `ROM` = MAC de `en0` | ✅ Igual en NVRAM |
| `MLB` en NVRAM | ✅ Igual que la config |
| NVRAM nativa | ✅ |
| `en0` integrada | ❌ → ✅ con `built-in` |

La Realtek RTL8111H salía con `IOBuiltin = No`. Con `ioreg` saqué su ruta (`PCI0` → `PEX4@1C,4` → `ethernet@0`) y añadí `built-in = 01` en `PciRoot(0x0)/Pci(0x1C,0x4)/Pci(0x0,0x0)`. Tras reiniciar, `en0` quedó con `IOBuiltin = Yes` e `IOPrimaryInterface = Yes`, e inicié sesión en iCloud desde Ajustes.

**Sin emulación T2.** Un `MacPro7,1` sin T2 funciona con iCloud. Activar `SecureBootModel`/`ApECID` no es compatible con este sistema: el parche Polaris rompe el sello del volumen y SIP va parcialmente desactivado.

> Pendiente: probar iMessage y FaceTime con un mensaje y una llamada reales.

## Respaldo y límites

Conservo en el USB la EFI 1.0.7 DEBUG anterior en `respaldos/EFI-OC107-FUNCIONA-pre108-20261128-231829/` y una copia de la ESP antes de añadir OpenCore. Ya no hay CachyOS en el PM9A1: si la ESP falla, arranco desde el USB OPENCORE y restauro la ESP desde el respaldo que hice antes de quitar systemd-boot. No he probado esa restauración. El tema OcBinaryData no declara licencia en la API de GitHub; enlazo y acredito el origen de sus recursos.
