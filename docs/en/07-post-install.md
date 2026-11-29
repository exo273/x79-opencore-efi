# 7. Post-install: OpenCore 1.0.8 RELEASE

[Español](../es/07-postinstalacion.md) · [Index](../../README.md)

> **Status: boot test pending.** This page describes the variant **active on the OPENCORE USB**, not the published EFI in this branch: the repository's `EFI/` remains OpenCore 1.0.7 DEBUG until the new variant boots successfully. Do not copy the repository's `EFI/` expecting 1.0.8 yet.

## Changes staged

- Official **OpenCore 1.0.8 RELEASE** binaries (`BOOTx64.efi`, `OpenCore.efi`, `OpenRuntime.efi`, `OpenHfsPlus.efi`, `ResetNvramEntry.efi`, `ToggleSipEntry.efi`, `OpenShell.efi`) plus `OpenCanopy.efi` from the [same release](https://github.com/acidanthera/OpenCorePkg/releases/tag/1.0.8). RELEASE ZIP SHA-256: `2011e8b7216ecb2645d97ea710df965947edd406846e92050b9bc4190be6d27b` (GitHub digest and locally verified).
- Graphical picker `PickerMode=External`, **`Acidanthera\GoldenGate`** theme from [OcBinaryData](https://github.com/acidanthera/OcBinaryData) (commit `640e7e9240938f2529e725351e1e1150dc3569db`): dark default background, restrained gray icons, official fonts and labels. No additional background image or audio. Picker always visible, 10-second timeout.
- `HideAuxiliary=true`: **Space** reveals Recovery, Reset NVRAM, Toggle SIP and OpenShell. These recovery tools were retained; only the `ControlMsrE2.efi` diagnostic was removed from the new variant.
- Removed **only `-v`** from `boot-args`. Kept `keepsyms=1`, `debug=0x100`, `npci=0x3000`, `-amfipassbeta` and all required patches, kexts and SSDTs. `ApplePanic=true` remains; `AppleDebug`, `SysReport` and OpenCore debug output (`Target=0`) were disabled. **This quiet variant does not write an OpenCore log file for troubleshooting**; use the backup EFI if necessary.
- 1.0.8 schema compatibility: empty `Mask` and `ReplaceMask` in the six Tahoe patches, `HideVerbose=false` on all drivers; OpenCanopy added as a RELEASE driver. Matching 1.0.8 `ocvalidate`: **0 issues**; `plutil -lint`: **OK**. The active config is identical to `config-tahoe-oc108-postinstall-prueba.plist`.

## Safety and boot test

1. **Complete backup** of the working 1.0.7 DEBUG EFI, SHA-256 verified, at `OPENCORE/respaldos/EFI-OC107-FUNCIONA-pre108-20261128-231829/`. The USB still holds `EFI/OC/config-tahoe-FUNCIONA-polaris-26V2.plist` and the install variant. **Restoring an old config alone is insufficient**: to roll back to 1.0.7, restore the *entire* `EFI/` directory including `BOOTx64.efi`, `OpenCore.efi` and drivers.
2. Reboot **with the USB attached**. Check that the graphical picker lists macOS and boots Tahoe, then verify `sw_vers`, `system_profiler SPDisplaysDataType` (RX 580, Metal 2) and 16 threads. Do not reset NVRAM for this test.
3. **CachyOS is not guaranteed to appear in OpenCanopy**: the previous EFI did not include `OpenLinuxBoot.efi`, and the PM9A1 ESP could not be mounted from macOS to identify its Linux loader. Until verified, boot CachyOS using the BIOS boot menu. No speculative Linux entry was added, and its partition was not modified.
4. If the picker or Tahoe fails to boot, use the BIOS menu to boot CachyOS, mount the USB and restore the complete `EFI/` directory from the backup. Compare hashes before rebooting; **do not** mix 1.0.7 and 1.0.8 binaries.
5. After a successful boot, publish the newly sanitized EFI on the `tahoe` branch and remove files not referenced by its config there. On the USB, delete old test configs only after verifying the new boot, keeping the working backup separately.

> The OcBinaryData theme repository declares no license through the GitHub API; credit and link to its source. Only assets needed by the selected picker will be included in the EFI repo.
