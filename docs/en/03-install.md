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
Install **with** `-amd_no_dgpu_accel` in boot-args (already in the EFI).

Recovery → Disk Utility → install Sonoma onto `macOS`. On each reboot pick `macOS Installer` in OpenCore until it disappears.

## Remove `-amd_no_dgpu_accel` after installing

> [!IMPORTANT]
> This repo's EFI ships with `-amd_no_dgpu_accel` **on purpose**: it is the **install** configuration. With it the RX 580 runs unaccelerated. After installing, remove it **and apply OCLP root patches**.

Since Ventura, Apple's AMD drivers (`AMDRadeonX4000`) use **AVX2**, which the E5-2650 v2 lacks. So on this CPU removing the flag **is not enough**: OCLP installs Monterey's (12.5, non-AVX2) Polaris drivers. Result: acceleration with **Metal 2** (not Metal 3), somewhat slower than on an AVX2 CPU.

1. Boot macOS with the flag still set, open OpenCore-Patcher and apply **Post-Install Root Patch** (it detects "AMD Legacy GCN/Polaris, non-AVX2"). Reboot.
2. In `config.plist` → `NVRAM > Add > 7C436110-AB2A-4BBB-A880-FE41995C9F82 > boot-args`, delete `-amd_no_dgpu_accel` and **keep `npci=0x3000`**.
3. In the OpenCore picker use **Space → Reset NVRAM** once, then boot.
4. Check:
   ```bash
   system_profiler SPDisplaysDataType | grep -iE "metal|vram|chipset"
   ```
   Result on this machine: `Metal Support: Metal 2`, 8 GB VRAM.

If it goes black or panics: Reset NVRAM, put the flag back and revert root patches from OCLP.

> On **Tahoe**, OCLP no longer covers Polaris: miramwh's manual patch is required (`manual.amd.polaris.patch.v8.py`, macOS 26 only, needs the KDK).

## Post-install (from a phone, over SSH)
CachyOS and macOS can't run at the same time, so the SSH client is a phone (Termius).

```bash
sudo systemsetup -setremotelogin on
sudo softwareupdate --schedule off
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticallyInstallMacOSUpdates -bool false
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticCheckEnabled -bool false
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticDownload -bool false
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate CriticalUpdateInstall -bool false
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate ConfigDataInstall -bool false
```

> **Important:** `--schedule off` alone isn't enough. With automatic checking on, `com.apple.MobileSoftwareUpdate.UpdateBrainService` can sit at ~280 % CPU for hours and the whole system feels slow (see [known issues](06-known-issues.md#3-general-slowness-updatebrainservice)). Also turn everything off in **Settings > General > Software Update > Automatic Updates**, and check that `softwareupdate --schedule` says *turned off*.

Data miramwh asks for to build the Tahoe config:
```bash
ioreg -p IODeviceTree -w0 | grep -E "SCK0|C00[0-9A-B]|CPU[0-9]|PR0" | head -30
system_profiler SPDisplaysDataType | grep -iE "metal|vram|chipset"
sysctl -n hw.ncpu
```

## Check the CPU clock

If the system feels slow even with GPU acceleration, measure the real CPU clock. Without an `SSDT-PM` for your exact CPU it stays at ~1.2 GHz. How to measure it and generate the table: [issue 5](06-known-issues.md#5-cpu-stuck-at-12-ghz-no-turbo).

## Moving the EFI to the NVMe
Copy `EFI/OC` into the PM9A1 ESP (`nvme0n1p1`) **without overwriting** `EFI/BOOT` or the Linux boot manager; add a boot entry. While debugging, keep booting from the USB.
