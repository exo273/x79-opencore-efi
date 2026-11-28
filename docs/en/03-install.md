# 3. Install & post-install

[Español](../es/03-instalacion.md) · [Index](../../README.md)

## Prepare
1. FAT32 USB with this repo's `EFI/`; add your SMBIOS.
2. Sonoma recovery via `macrecovery.py` (OpenCorePkg) into `com.apple.recovery.boot/`:
   ```bash
   python3 macrecovery.py -b Mac-827FAC58A8FDFA22 -m 00000000000000000 download
   ```
   (no TTY: `script -qec "python3 ./macrecovery.py ..." /dev/null`)
3. BIOS as in [Hardware & BIOS](01-hardware-bios.md). **Above 4G and ReBAR disabled.**

## Dual boot with Linux
The Linux ext4 root was shrunk to 130 GiB from a live USB and `p3` (`macOS`, type AF0A) was created. In Disk Utility **erase only that partition** as APFS, never the whole disk.

## Install
Recovery → Disk Utility → install Sonoma onto `macOS`. On each reboot pick `macOS Installer` in OpenCore until it disappears.

## Post-install (from a phone, over SSH)
CachyOS and macOS can't run at the same time, so the SSH client is a phone (Termius).

```bash
sudo systemsetup -setremotelogin on
sudo softwareupdate --schedule off
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticallyInstallMacOSUpdates -bool false
```

Data miramwh asks for to build the Tahoe config:
```bash
ioreg -p IODeviceTree -w0 | grep -E "SCK0|C00[0-9A-B]|CPU[0-9]|PR0" | head -30
system_profiler SPDisplaysDataType | grep -iE "metal|vram|chipset"
sysctl -n hw.ncpu
```

## Moving the EFI to the NVMe
Copy `EFI/OC` into the PM9A1 ESP (`nvme0n1p1`) **without overwriting** `EFI/BOOT` or the Linux boot manager; add a boot entry. While debugging, keep booting from the USB.
