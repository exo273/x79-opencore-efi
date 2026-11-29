# 7. Postinstalación: OpenCore 1.0.8 RELEASE y arranque desde el PM9A1

[English](../en/07-post-install.md) · [Índice](../../README.md)

En mi X79, Tahoe 26.7.3 arranca **sin el USB** desde la ESP del Samsung PM9A1 con OpenCore 1.0.8 RELEASE. Vi el selector GoldenGate con iconos, confirmé 16 hilos y la RX 580 con Metal 2. La `config.plist` del repositorio está anonimizada: no sirve para arrancar sin generar serial, MLB, UUID y ROM propios.

## De DEBUG a RELEASE

Descargué el [ZIP oficial OpenCore 1.0.8 RELEASE](https://github.com/acidanthera/OpenCorePkg/releases/tag/1.0.8) (SHA-256 `2011e8b7216ecb2645d97ea710df965947edd406846e92050b9bc4190be6d27b`) y usé sus `BOOTx64.efi`, `OpenCore.efi`, `OpenRuntime.efi`, `OpenHfsPlus.efi`, `ResetNvramEntry.efi`, `ToggleSipEntry.efi`, `OpenShell.efi` y `OpenCanopy.efi`. Para el selector elegí `Acidanthera\GoldenGate` de [OcBinaryData](https://github.com/acidanthera/OcBinaryData), commit `640e7e9240938f2529e725351e1e1150dc3569db`, con fondo predeterminado oscuro, sin audio ni fondo añadido.

Configuré `PickerMode=External`, `ShowPicker=true`, 10 segundos de espera y `HideAuxiliary=true`. Con Espacio puedo mostrar Recovery y las herramientas auxiliares; no he probado cada herramienta por separado. Quité `-v` de `boot-args`, mantuve los parches y kexts de Tahoe, desactivé `AppleDebug`, `SysReport` y el log de OpenCore a archivo (`Target=0`), y conservé `ApplePanic=true`. Para ajustarme al esquema 1.0.8 añadí `Mask` y `ReplaceMask` vacíos a los seis parches Tahoe y `HideVerbose=false` a los drivers. Retiré solo `ControlMsrE2.efi`, una herramienta diagnóstica. `ocvalidate` 1.0.8 terminó sin problemas y `plutil -lint` dio OK.

El primer arranque con 1.0.8 llegó a Tahoe, pero mostró el **menú de texto numerado**. Había copiado `Font_1x.bin` y `Font_2x.bin`, pero olvidé `Font_1x.png` y `Font_2x.png`. Añadí esas imágenes oficiales y comprobé sus hashes. En el siguiente arranque apareció **GoldenGate con iconos**. La EFI publicada incluye los cuatro archivos de fuente.

## Conservar CachyOS y quitar el USB

La ESP del PM9A1 ya tenía **systemd-boot**, las entradas de CachyOS y su `EFI/BOOT/BOOTX64.EFI`. Confirmé que ese archivo coincidía con `EFI/systemd/systemd-bootx64.efi`. Antes de escribir guardé los 22 archivos existentes de la ESP, incluidas las imágenes de Linux, en el USB bajo `respaldos/PM9A1-ESP-pre-OpenCore-20261128-235200/` y verifiqué un manifiesto SHA-256.

Copié los archivos activos de OpenCore a **`EFI/OC/`** de la ESP; dejé intactos `EFI/BOOT/BOOTX64.EFI`, `EFI/systemd/`, `loader/loader.conf` y las entradas Linux. En `loader/entries/macos-tahoe.conf` añadí:

```ini
title macOS Tahoe (OpenCore)
efi /EFI/OC/OpenCore.efi
```

Comprobé que los binarios, la config privada y los recursos copiados coincidieran con el USB, que `ocvalidate` 1.0.8 no encontrara problemas, que `plutil -lint` terminara en OK y que `diskutil verifyVolume` aprobara la ESP. Desmonté la ESP y el USB antes de reiniciar. Ya sin USB, elegí macOS Tahoe desde el disco y comprobé `opencore-version=REL-108-2026-09-27`, 16 hilos, RX 580 8 GB y Metal 2.

**No copies la carpeta `EFI/` de este repo encima de toda la ESP del PM9A1:** su `BOOTx64.efi` pertenece a OpenCore y sustituiría el fallback de CachyOS. Para este esquema dual boot se conserva el fallback Linux y se integra **solo `EFI/OC/`** junto con la entrada de systemd-boot. No añadí `OpenLinuxBoot.efi` ni afirmo que OpenCanopy arranque CachyOS directamente.

## Respaldo y límites

Conservo en el USB la EFI 1.0.7 DEBUG anterior en `respaldos/EFI-OC107-FUNCIONA-pre108-20261128-231829/` y una copia de la ESP antes de añadir OpenCore. Si falla esta configuración, puedo arrancar CachyOS desde el menú UEFI y recuperar los archivos originales de la ESP sin mezclar binarios 1.0.7 y 1.0.8. No he probado esa restauración. El tema OcBinaryData no declara licencia en la API de GitHub; enlazo y acredito el origen de sus recursos.
