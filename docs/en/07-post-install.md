# 7. Post-install: OpenCore 1.0.8 RELEASE and booting from the PM9A1

[Español](../es/07-postinstalacion.md) · [Index](../../README.md)

On my X79, Tahoe 26.7.3 boots **without the USB** from the Samsung PM9A1 ESP using OpenCore 1.0.8 RELEASE. I saw the GoldenGate picker with icons and confirmed 16 threads and RX 580 Metal 2. The repository's `config.plist` is anonymized: it requires your own serial, MLB, UUID and ROM before use.

## From DEBUG to RELEASE

I downloaded the [official OpenCore 1.0.8 RELEASE ZIP](https://github.com/acidanthera/OpenCorePkg/releases/tag/1.0.8) (SHA-256 `2011e8b7216ecb2645d97ea710df965947edd406846e92050b9bc4190be6d27b`) and used its `BOOTx64.efi`, `OpenCore.efi`, `OpenRuntime.efi`, `OpenHfsPlus.efi`, `ResetNvramEntry.efi`, `ToggleSipEntry.efi`, `OpenShell.efi` and `OpenCanopy.efi`. For the picker I chose `Acidanthera\GoldenGate` from [OcBinaryData](https://github.com/acidanthera/OcBinaryData), commit `640e7e9240938f2529e725351e1e1150dc3569db`, with a dark default background and no added wallpaper or audio.

I set `PickerMode=External`, `ShowPicker=true`, a 10-second timeout and `HideAuxiliary=true`. Space reveals Recovery and auxiliary tools; I haven't tested each tool separately. I removed `-v` from `boot-args`, retained the Tahoe patches and kexts, turned off `AppleDebug`, `SysReport` and OpenCore file logging (`Target=0`), and kept `ApplePanic=true`. For the 1.0.8 schema I added empty `Mask` and `ReplaceMask` keys to the six Tahoe patches and `HideVerbose=false` to the drivers. I removed only `ControlMsrE2.efi`, a diagnostic tool. The matching 1.0.8 `ocvalidate` reported no issues; `plutil -lint` passed.

The first 1.0.8 boot reached Tahoe but showed the **numbered text menu**. I had copied `Font_1x.bin` and `Font_2x.bin` but missed `Font_1x.png` and `Font_2x.png`. I added those official images and checked their hashes. On the next boot **GoldenGate appeared with icons**. The published EFI includes all four font files.

## Keeping CachyOS and removing the USB

The PM9A1 ESP already held **systemd-boot**, CachyOS entries and its `EFI/BOOT/BOOTX64.EFI`. I confirmed that file matched `EFI/systemd/systemd-bootx64.efi`. Before making changes I saved the 22 existing ESP files, including Linux boot images, to the USB under `respaldos/PM9A1-ESP-pre-OpenCore-20261128-235200/` and verified a SHA-256 manifest.

I copied the active OpenCore files into **`EFI/OC/`** on the ESP, leaving `EFI/BOOT/BOOTX64.EFI`, `EFI/systemd/`, `loader/loader.conf` and the Linux entries untouched. I added `loader/entries/macos-tahoe.conf`:

```ini
title macOS Tahoe (OpenCore)
efi /EFI/OC/OpenCore.efi
```

I compared the copied binaries, private config and resources with the USB, ran the matching 1.0.8 `ocvalidate` with no issues, checked `plutil -lint` and `diskutil verifyVolume`, then unmounted the ESP and USB before rebooting. Without the USB, I selected macOS Tahoe from the disk and confirmed `opencore-version=REL-108-2026-09-27`, 16 threads, RX 580 8 GB and Metal 2.

**Do not copy this repository's entire `EFI/` folder over the PM9A1 ESP:** its `BOOTx64.efi` belongs to OpenCore and would replace CachyOS's fallback. For this dual-boot arrangement, keep the Linux fallback and integrate **only `EFI/OC/`** with the systemd-boot entry. I did not add `OpenLinuxBoot.efi` and do not claim OpenCanopy boots CachyOS directly.

## Backups and limits

I kept the older 1.0.7 DEBUG EFI on the USB under `respaldos/EFI-OC107-FUNCIONA-pre108-20261128-231829/`, plus a copy of the ESP from before adding OpenCore. If this configuration fails, I can boot CachyOS from the UEFI menu and restore the original ESP files without mixing 1.0.7 and 1.0.8 binaries. I have not tested that restoration. The OcBinaryData theme has no declared license in GitHub's API; I link and credit its source.
