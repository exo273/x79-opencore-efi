# 7. Post-install: OpenCore 1.0.8, the whole PM9A1 and iCloud

[Español](../es/07-postinstalacion.md) · [Index](../../README.md)

On my X79, Tahoe 26.7.3 boots **without the USB** from the Samsung PM9A1 ESP using OpenCore 1.0.8 RELEASE. I saw the GoldenGate picker with icons and confirmed 16 threads and RX 580 Metal 2. The repository's `config.plist` is anonymized: it requires your own serial, MLB, UUID and ROM before use.

## From DEBUG to RELEASE

I downloaded the [official OpenCore 1.0.8 RELEASE ZIP](https://github.com/acidanthera/OpenCorePkg/releases/tag/1.0.8) (SHA-256 `2011e8b7216ecb2645d97ea710df965947edd406846e92050b9bc4190be6d27b`) and used its `BOOTx64.efi`, `OpenCore.efi`, `OpenRuntime.efi`, `OpenHfsPlus.efi`, `ResetNvramEntry.efi`, `ToggleSipEntry.efi`, `OpenShell.efi` and `OpenCanopy.efi`. For the picker I chose `Acidanthera\GoldenGate` from [OcBinaryData](https://github.com/acidanthera/OcBinaryData), commit `640e7e9240938f2529e725351e1e1150dc3569db`, with a dark default background and no added wallpaper or audio.

I set `PickerMode=External`, `ShowPicker=true`, a 10-second timeout and `HideAuxiliary=true`. Space reveals Recovery and auxiliary tools; I haven't tested each tool separately. I removed `-v` from `boot-args`, retained the Tahoe patches and kexts, turned off `AppleDebug`, `SysReport` and OpenCore file logging (`Target=0`), and kept `ApplePanic=true`. For the 1.0.8 schema I added empty `Mask` and `ReplaceMask` keys to the six Tahoe patches and `HideVerbose=false` to the drivers. I removed only `ControlMsrE2.efi`, a diagnostic tool. The matching 1.0.8 `ocvalidate` reported no issues; `plutil -lint` passed.

The first 1.0.8 boot reached Tahoe but showed the **numbered text menu**. I had copied `Font_1x.bin` and `Font_2x.bin` but missed `Font_1x.png` and `Font_2x.png`. I added those official images and checked their hashes. On the next boot **GoldenGate appeared with icons**. The published EFI includes all four font files.

## Tahoe on the whole PM9A1, no CachyOS

At first I kept CachyOS on the PM9A1 and added a `macOS Tahoe (OpenCore)` entry to its systemd-boot, without touching its `EFI/BOOT/BOOTX64.EFI`. Once Tahoe was stable, I decided to give the whole disk to macOS.

**The problem.** CachyOS (130 GiB) sat **before** the APFS container (106.5 GiB), and `diskutil apfs resizeContainer` only grows into space **after** it. Deleting Linux alone wouldn't help.

**What I did**, from the CachyOS live ISO (Ventoy), with the script [`docs/scripts/mover-apfs.sh`](../scripts/mover-apfs.sh):

1. Identified the partitions by PARTUUID and checked the model, the sectors and that nothing on the NVMe was mounted. I ran it first without `--ejecutar`, which only checks.
2. Saved the GPT, the ESP and a `zstd` image of the APFS to the `Aphelion` RAIDZ1 (imported in Linux), and verified the image with SHA-256.
3. Copied the APFS sector by sector to the start of the Linux space. It fits whole (106.5 < 130 GiB) and doesn't overlap the original. I verified the copy with SHA-256.
4. Rewrote the GPT with `sgdisk`: deleted Linux and the old APFS and created a single APFS partition at the start **with the same PARTUUID**, so nothing changed for OpenCore or macOS.

Tahoe booted from the copy. Then I grew the container:

```bash
sudo diskutil apfs resizeContainer disk2 0
```

It ended at 253.9 GB; `diskutil verifyVolume` found no problems. I reinstalled nothing: the Polaris patch, settings and data are unchanged.

## OpenCore directly, no systemd-boot

With Linux gone, I replaced `EFI/BOOT/BOOTX64.EFI` (it was systemd-boot 262.2) with **OpenCore 1.0.8**'s `BOOTx64.efi`, and removed `EFI/systemd`, `EFI/Linux`, `loader/` and the CachyOS kernels. The ESP now holds `EFI/APPLE`, `EFI/BOOT` and `EFI/OC` (13 MB). I backed up the whole ESP first and verified the backup with SHA-256.

In the config I changed `LauncherOption` from `Disabled` to `Full`: OpenCore creates its own firmware boot entry and keeps it first. `BOOTX64.EFI` remains as a fallback path if the firmware loses it.

The picker also showed a **"NO NAME"** entry: the ESP itself, because of that `BOOTX64.EFI`. I hid it with `EFI/BOOT/.contentVisibility` containing only `Disabled` (no newline), the mechanism OpenCore documents. Now the picker shows only `macOS`; Recovery and the rest are still behind Space.

## iCloud and iServices

I checked what iCloud, iMessage and FaceTime need on a Mac without T2:

| Requirement | Status |
|---|---|
| `MacPro7,1` SMBIOS with my own serial, MLB and UUID | ✅ The `system-id` OpenCore provides matches the config |
| `ROM` = `en0` MAC | ✅ Same in NVRAM |
| `MLB` in NVRAM | ✅ Same as the config |
| Native NVRAM | ✅ |
| `en0` built-in | ❌ → ✅ with `built-in` |

The Realtek RTL8111H showed `IOBuiltin = No`. I got its path from `ioreg` (`PCI0` → `PEX4@1C,4` → `ethernet@0`) and added `built-in = 01` at `PciRoot(0x0)/Pci(0x1C,0x4)/Pci(0x0,0x0)`. After a reboot, `en0` showed `IOBuiltin = Yes` and `IOPrimaryInterface = Yes`, and I signed in to iCloud from Settings.

**No T2 emulation.** A `MacPro7,1` without T2 works with iCloud. Enabling `SecureBootModel`/`ApECID` isn't compatible with this system: the Polaris patch breaks the volume seal and SIP is partly disabled.

> Still to do: test iMessage and FaceTime with a real message and call.

## Backups and limits

I kept the older 1.0.7 DEBUG EFI on the USB under `respaldos/EFI-OC107-FUNCIONA-pre108-20261128-231829/`, plus a copy of the ESP from before adding OpenCore. There's no CachyOS on the PM9A1 anymore: if the ESP fails, I boot from the OPENCORE USB and restore the ESP from the backup I took before removing systemd-boot. I have not tested that restoration. The OcBinaryData theme has no declared license in GitHub's API; I link and credit its source.
