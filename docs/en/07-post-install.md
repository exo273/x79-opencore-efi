# 7. Post-install: OpenCore 1.0.8 RELEASE

[Español](../es/07-postinstalacion.md) · [Index](../../README.md)

> **Status: Tahoe boots; the picker is unresolved.** This page describes the variant **active on the OPENCORE USB**, not the published EFI: the repository's `EFI/` is still OpenCore 1.0.7 DEBUG. With the 1.0.8 RELEASE binaries and boot-args without `-v`, Tahoe 26.7.3 boots from that USB. The OpenCanopy GoldenGate theme **does not show**: I saw OpenCore's numbered text menu instead. Tahoe booted normally; the graphical picker is not yet validated.

## What I set up

- Official **OpenCore 1.0.8 RELEASE** binaries (`BOOTx64.efi`, `OpenCore.efi`, `OpenRuntime.efi`, `OpenHfsPlus.efi`, `ResetNvramEntry.efi`, `ToggleSipEntry.efi`, `OpenShell.efi`) plus `OpenCanopy.efi` from the [same release](https://github.com/acidanthera/OpenCorePkg/releases/tag/1.0.8). RELEASE ZIP SHA-256: `2011e8b7216ecb2645d97ea710df965947edd406846e92050b9bc4190be6d27b` (matches GitHub's digest; I verified it after downloading).
- Graphical picker `PickerMode=External`, **`Acidanthera\GoldenGate`** theme from [OcBinaryData](https://github.com/acidanthera/OcBinaryData) (commit `640e7e9240938f2529e725351e1e1150dc3569db`): dark default background, restrained gray icons, official fonts and labels. No added background image or audio. Picker always visible, 10-second timeout.
- With `HideAuxiliary=true`, **Space** reveals Recovery, Reset NVRAM, Toggle SIP and OpenShell. I kept those recovery tools; I only removed the `ControlMsrE2.efi` diagnostic from the new variant.
- I removed **only `-v`** from `boot-args`. I kept `keepsyms=1`, `debug=0x100`, `npci=0x3000`, `-amfipassbeta` and all required patches, kexts and SSDTs. I left `ApplePanic=true` as it was; I turned off `AppleDebug`, `SysReport` and OpenCore debug output (`Target=0`). **That combination writes no OpenCore log file**: this boot left no `opencore-*.txt`.
- 1.0.8 schema compatibility: empty `Mask` and `ReplaceMask` in the six Tahoe patches, `HideVerbose=false` on all drivers; OpenCanopy added as a RELEASE driver. Matching 1.0.8 `ocvalidate`: **0 issues**; `plutil -lint`: **OK**. The active config is identical to `config-tahoe-oc108-postinstall-prueba.plist`.

## Boot

I booted with the USB attached: Tahoe 26.7.3 came up from this variant with boot-args without `-v`. The machine still runs 16 threads with the RX 580 on Metal 2. No Reset NVRAM.

## What's still unresolved: the picker

I saw OpenCore's **numbered text menu** instead of `Acidanthera\GoldenGate`. The config had `PickerMode=External` and enabled `OpenCanopy.efi`, and icons and labels were present. I had copied `Font_1x.bin` and `Font_2x.bin` but **omitted** `Font_1x.png` and `Font_2x.png`, which the picker needs. I added both official images from OcBinaryData to the USB and compared their contents with `cmp`; the matching 1.0.8 `ocvalidate` still reports no issues. **I have not rebooted to test this single change**, so GoldenGate is not yet confirmed working. The RELEASE variant retains `Target=0` and writes no `opencore-*.txt` log for the next boot.

The active 1.0.8 EFI stays at `/Volumes/OPENCORE/EFI`; I didn't move it.

## Backup and rollback

1. **Complete backup** of the working 1.0.7 DEBUG EFI, SHA-256 verified, at `/Volumes/OPENCORE/respaldos/EFI-OC107-FUNCIONA-pre108-20261128-231829/`. The USB still holds `EFI/OC/config-tahoe-FUNCIONA-polaris-26V2.plist` and the install variant. **Restoring an old config alone is insufficient**: to roll back to 1.0.7, restore the *entire* `EFI/` directory including `BOOTx64.efi`, `OpenCore.efi` and drivers.
2. **CachyOS is not guaranteed to appear in OpenCanopy**: the previous EFI did not include `OpenLinuxBoot.efi`, and I could not mount the PM9A1 ESP from macOS to identify its Linux loader. Until tested, boot CachyOS from the BIOS boot menu. I added no speculative Linux entry and didn't touch its partition.
3. If the picker or Tahoe fails to boot, use the BIOS menu to boot CachyOS, mount the USB and restore the complete `EFI/` directory from the backup. Compare hashes before rebooting; **do not** mix 1.0.7 and 1.0.8 binaries.
4. On the USB, delete old test configs only after verifying the boot, keeping the working backup separately.

## Published EFI

I left OpenCore 1.0.7 DEBUG on GitHub. The 1.0.8 RELEASE EFI is only on the USB: Tahoe booted, but the graphical picker has not been confirmed. This branch contains no 1.0.8 binaries or GoldenGate resources.

> The OcBinaryData theme repository declares no license through the GitHub API; I credit and link to its source. I won't add assets to the EFI repo that the chosen picker doesn't need.
