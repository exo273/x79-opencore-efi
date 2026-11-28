# 3. Instalación y post-instalación

[English](../en/03-install.md) · [Índice](../../README.md)

## Preparar
1. USB FAT32 con `EFI/` de este repo; agrega tu SMBIOS.
2. Recovery de Sonoma con `macrecovery.py` (OpenCorePkg) en `com.apple.recovery.boot/`:
   ```bash
   python3 macrecovery.py -b Mac-827FAC58A8FDFA22 -m 00000000000000000 download
   ```
   (sin TTY: `script -qec "python3 ./macrecovery.py ..." /dev/null`)
3. BIOS como en [Hardware y BIOS](01-hardware-bios.md). **Above 4G y ReBAR desactivados.**

## Dual boot con Linux
Se redujo la raíz ext4 de Linux a 130 GiB desde un live USB y se creó `p3` (`macOS`, tipo AF0A). En Utilidad de Discos **borra solo esa partición** como APFS; nunca el disco entero.

## Instalar
Se instala **con** `-amd_no_dgpu_accel` en los boot-args (ya viene en la EFI).

Recovery → Utilidad de Discos → instalar Sonoma en `macOS`. Reinicios: elegir `macOS Installer` en OpenCore hasta que desaparezca.

## Quitar `-amd_no_dgpu_accel` después de instalar

> [!IMPORTANT]
> La EFI de este repo trae `-amd_no_dgpu_accel` **a propósito**: es la configuración para **instalar**. Con ella la RX 580 funciona sin aceleración. Después de instalar se quita **y se aplican los root patches de OCLP**.

Desde Ventura, los drivers AMD de Apple (`AMDRadeonX4000`) usan **AVX2**, y el E5-2650 v2 no lo tiene. Por eso, en esta CPU, quitar el flag **no basta**: OCLP instala los drivers Polaris de Monterey (12.5, sin AVX2). Resultado: aceleración con **Metal 2** (no Metal 3) y algo más lenta que en una CPU con AVX2.

1. Entra a macOS con el flag puesto, abre OpenCore-Patcher y aplica **Post-Install Root Patch** (detecta "AMD Legacy GCN/Polaris, non-AVX2"). Reinicia.
2. En `config.plist` → `NVRAM > Add > 7C436110-AB2A-4BBB-A880-FE41995C9F82 > boot-args`, borra `-amd_no_dgpu_accel` y **deja `npci=0x3000`**.
3. En el selector de OpenCore usa **Espacio → Reset NVRAM** una vez y arranca.
4. Comprueba:
   ```bash
   system_profiler SPDisplaysDataType | grep -iE "metal|vram|chipset"
   ```
   Resultado en este equipo: `Metal Support: Metal 2`, VRAM 8 GB.

Si queda en negro o da panic: Reset NVRAM, vuelve a poner el flag y revierte los root patches desde OCLP.

> En **Tahoe**, OCLP ya no cubre Polaris: hace falta el parche manual de miramwh (`manual.amd.polaris.patch.v8.py`, solo macOS 26, requiere KDK).

## Post-instalación (desde el teléfono, por SSH)
CachyOS y macOS no corren a la vez, así que el cliente SSH es el teléfono (Termius).

```bash
sudo systemsetup -setremotelogin on
sudo softwareupdate --schedule off
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticallyInstallMacOSUpdates -bool false
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticCheckEnabled -bool false
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticDownload -bool false
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate CriticalUpdateInstall -bool false
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate ConfigDataInstall -bool false
```

> **Importante:** `--schedule off` solo no basta. Con la búsqueda automática activa, `com.apple.MobileSoftwareUpdate.UpdateBrainService` puede quedarse horas usando ~280 % de CPU y el sistema se siente lento (ver [problemas conocidos](06-problemas-conocidos.md#3-lentitud-general-updatebrainservice)). Desactiva también todo en **Ajustes > General > Actualización de software > Actualizaciones automáticas**, y comprueba con `softwareupdate --schedule` que diga *turned off*.

Datos que pide miramwh para la config de Tahoe:
```bash
ioreg -p IODeviceTree -w0 | grep -E "SCK0|C00[0-9A-B]|CPU[0-9]|PR0" | head -30
system_profiler SPDisplaysDataType | grep -iE "metal|vram|chipset"
sysctl -n hw.ncpu
```

## Comprobar la frecuencia del CPU

Si el sistema se siente lento aunque la GPU esté acelerada, mide la frecuencia real del CPU. Sin un `SSDT-PM` para tu CPU exacto se queda a ~1,2 GHz. Cómo medirla y cómo generar la tabla: [problema 5](06-problemas-conocidos.md#5-cpu-clavado-a-12-ghz-sin-turbo).

## Pasar la EFI al NVMe
Copiar `EFI/OC` a la ESP del PM9A1 (`nvme0n1p1`) **sin pisar** `EFI/BOOT` ni el gestor de Linux; añadir una entrada de arranque. Mientras se depura, mejor seguir arrancando desde el USB.
