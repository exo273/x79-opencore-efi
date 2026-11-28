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
Recovery → Utilidad de Discos → instalar Sonoma en `macOS`. Reinicios: elegir `macOS Installer` en OpenCore hasta que desaparezca.

## Post-instalación (desde el teléfono, por SSH)
CachyOS y macOS no corren a la vez, así que el cliente SSH es el teléfono (Termius).

```bash
sudo systemsetup -setremotelogin on
sudo softwareupdate --schedule off
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticallyInstallMacOSUpdates -bool false
```

Datos que pide miramwh para la config de Tahoe:
```bash
ioreg -p IODeviceTree -w0 | grep -E "SCK0|C00[0-9A-B]|CPU[0-9]|PR0" | head -30
system_profiler SPDisplaysDataType | grep -iE "metal|vram|chipset"
sysctl -n hw.ncpu
```

## Pasar la EFI al NVMe
Copiar `EFI/OC` a la ESP del PM9A1 (`nvme0n1p1`) **sin pisar** `EFI/BOOT` ni el gestor de Linux; añadir una entrada de arranque. Mientras se depura, mejor seguir arrancando desde el USB.
