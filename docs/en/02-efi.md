# 2. The EFI explained

[Español](../es/02-efi.md) · [Index](../../README.md)

OpenCore **1.0.8 RELEASE**. On the PM9A1 I booted Tahoe 26.7.3 without the USB, with GoldenGate, 16 threads and RX 580 Metal 2. I validated the config with matching `ocvalidate` 1.0.8 without issues; serial, MLB, UUID and ROM are anonymized on GitHub. The internal ESP now runs this same EFI with my SMBIOS ([post-install](07-post-install.md)).

## SMBIOS

`MacPro7,1`, `UpdateSMBIOSMode = Create`. **Serial, MLB, UUID and ROM are blank in the repo**: generate yours with GenSMBIOS. For iCloud/iMessage the `ROM` must be `en0`'s MAC.

## DeviceProperties

| Path | Property | Why |
|---|---|---|
| `PciRoot(0x0)/Pci(0x1b,0x0)` | `layout-id = 0b000000` | Audio (AppleALC, layout 11) |
| `PciRoot(0x0)/Pci(0x1C,0x4)/Pci(0x0,0x0)` | `built-in = 01` | Realtek RTL8111H as a built-in interface; without it `en0` shows `IOBuiltin = No` and iServices may fail ([see](07-post-install.md#icloud-and-iservices)) |

## ACPI (from esctech, same board)

| Table | Purpose |
|---|---|
| `esc-DSDT.aml` | **Stock DSDT of this board** with two changes: sequential processor IDs (`C010`=0x10, …; stock jumps to 0x80) and the **MMIOH window zeroed** |
| `esc-SSDT-UNC.aml` | Disables the uncore devices that break `IOPCIFamily`/`AppleACPIPlatform` on X79 since Big Sur |
| `esc-SSDT-EC.aml` | Fake EC |
| `esc-SSDT-HDEF.aml`, `esc-SSDT-IMEI.aml` | Audio and IMEI |
| `SSDT-PM-2650v2.aml` | **Mine, not esctech's.** Power management for the E5-2650 v2 (ssdtPRGen, `plugin-type = 0`): without it my CPU stayed at 1.2 GHz. Regenerate it for any other CPU ([see](06-known-issues.md#5-cpu-stuck-at-12-ghz-no-turbo)) |

I removed `esc-SSDT-PLUG.aml` (`plugin-type = 1`): it doesn't fit Ivy Bridge.

ACPI patches: HPET `_CRS`→`XCRS`, TMR/PIC/RTC IRQ (the classic Dortania set), and USB renames `EUSB/USBE/EHC1/EHC2` → `EH01/EH02`.

> I tried it and dropped it: my own 1-socket DSDT + `SSDT-CpuPm-1S`. The kernel boots but hangs at PCI configuration. See [troubleshooting](04-troubleshooting.md).

## Kexts

| Kext | Version | Purpose |
|---|---|---|
| Lilu | 1.7.2 | Patch engine (needed by the others) |
| VirtualSMC + SMCProcessor + SMCSuperIO | 1.3.8 | SMC emulation, sensors |
| WhateverGreen | 1.7.1 | GPU (Darwin ≤ 24 only) |
| AppleALC | 1.9.8 | Audio, `alcid=11` |
| RealtekRTL8111 | 3.0.0 | Ethernet RTL8111H |
| NVMeFix | 1.1.3 | PM9A1 NVMe power management |
| CryptexFixup | 1.0.5 | Non-AVX2 CPU (Ventura+) |
| RestrictEvents | 1.1.7 | `revpatch=sbvmm` (updates on unsupported CPU) |
| AMFIPass | 1.4.1 | For OCLP root patches |
| KDKlessWorkaround | 1.0.0 | Non-AVX2 Polaris before root patching |
| AppleIntelCPUPowerManagement(+Client) | 222.0.0 | Ivy Bridge power management (OCLP) |
| VoodooTSCSync | 1.x | Kernel-side TSC sync |
| USBPorts-esc | 1.0 | USB map EH01/EH02 (from esctech, `model` = MacPro7,1) |
| CtlnaAHCIPort | 341.0.2 | **Tahoe only** (Darwin 25). X79/C602 SATA `pci8086,1d02` with one added personality ([see](06-known-issues.md#6-sata-ii-disks-timeouts-and-no-raid)) |

## Kernel patches (from miramwh)

| Identifier | Min–Max kernel | Find → Replace | Count |
|---|---|---|---|
| `com.apple.iokit.IOPCIFamily` | 23.0.0 – | `4584e4754b` → `4584e4eb4b` | 1 |
| `kernel` | 21.0.0 – 24.99.99 | `48000000020000480000580000000f0000000000` → `…669066906690` | 3 |
| `kernel` | 21.0.0 – 24.99.99 | `480000800400000f0000000000` → `…669066906690` | 2 |

- **IOPCIFamily (Sonoma+)**: fixes PCI enumeration on X79 (OCLP).
- **Non-monotonic**: neutralise `panic("Non-monotonic time…")` in `thread_quantum_expire/thread_unblock/thread_invoke/thread_dispatch`. The TSC is never perfect and Monterey+ panics on it. **Darwin 21–24 only**; Tahoe uses the 6 in the next section.

## What Tahoe adds

The Tahoe config is the Sonoma one that works for me plus the following, taken from [miramwh's Tahoe EFI](https://github.com/miramwhr-create/MacHackvery/releases/tag/MacOS26Miramwh). **Everything has `MinKernel` 25.0.0 or 25.6.0**, so nothing applies on Sonoma (Darwin 23).

**Tahoe non-monotonic patches** (`kernel`, `MinKernel = MaxKernel = 25.6.0`, Count 1). Each `Find` matches exactly once in the 25G241, 25G332 and 25G342 kernels:

| Patch | Find → Replace |
|---|---|
| `quantum_expire` | `4c39fe0f8715030000` → `4c39fe909090909090` |
| `check_monotonic` | `4839fe7701` → `4839fe9090` |
| `thread_unblock` | `4839c60f8770030000` → `4839c6909090909090` |
| `block_reason1` | `4c39e60f87f9040000` → `4c39e6909090909090` |
| `block_reason2` | `4d3ba6900400000f82c8040000` → `4d3ba690040000909090909090` |
| `thread_dispatch` | `4c2bbb900400000f8250020000` → `4c2bbb90040000909090909090` |

**OCLP patches for root patching** (miramwh applies them from Darwin 20/22; here from 25.0.0 so Sonoma doesn't change):

| Patch | Identifier / Base |
|---|---|
| Disable Library Validation | `kernel` / `_cs_require_lv` → `b800000000c3` |
| Disable `_csr_check` in vnode signature checks | `com.apple.driver.AppleMobileFileIntegrity` / `_vnode_check_signature` |
| Disable APFS root hash validation | `com.apple.filesystems.apfs` / `_authenticate_root_hash` → `b800000000c3`. miramwh added it for a *root_hash mismatch* after the Polaris patch |

**`Kernel > Block`:** 11 `Exclude` entries (`MinKernel` 25.0.0) copied from miramwh's EFI for preparing unaccelerated Tahoe. They stayed enabled after the Polaris patch; on this boot OpenCore reported `Not Found` for all 11 and the AMD kexts loaded anyway. **I did not disable them** ([ch. 3](03-install.md#5-drop-the-install-settings)).

**What I didn't copy from miramwh's EFI, and why:**
- His `iMacPro1,1` SMBIOS and the matching `agdpmod=pikera` patch: I stay on `MacPro7,1`, which Tahoe supports.
- His `SSDT-PM.aml`: it targets an E5-1650 v2. I use mine.
- His ACPI, USB map (`USBMapTahoe`, `USBInjectAll`) and board-specific kexts (PS2, `AHCIPortInjector`…): this board uses esctech's ACPI and `USBPorts-esc`. `AppleUSBEHCI` still ships in 26.7.3.
- VoodooTSCSync 1.5.0: I kept 1.1, which already works here.

Kexts are the same as on Sonoma, plus `CtlnaAHCIPort` (Darwin 25 only). WhateverGreen doesn't load on Tahoe (`MaxKernel` 24.99.99).

## Relevant quirks

- **Booter:** `AvoidRuntimeDefrag`, `EnableSafeModeSlide`, `EnableWriteUnprotector`, `FixupAppleEfiImages`, `ProvideCustomSlide`, `SetupVirtualMap`.
- **Kernel:** `AppleXcpmExtraMsrs`, `DisableIoMapper`, `DisableLinkeditJettison`, `PanicNoKextDump`, `PowerTimeoutKernelPanic`, `ProvideCurrentCpuInfo`, `SetApfsTrimTimeout = -1`.
- **UEFI:** **`TscSyncTimeout = 500000`** (log: `OCCPU: Completed TSC sync with code - Success`), `IgnoreInvalidFlexRatio`, `ReleaseUsbOwnership`, `RequestBootVarRouting`, `EnableVectorAcceleration`.
- **Boot:** `LauncherOption = Full` (OpenCore creates and keeps its own entry first in `BootOrder`; needs `RequestBootVarRouting`), `HideAuxiliary = true`. `EFI/BOOT/.contentVisibility` (`Disabled`) hides the ESP itself from the picker.
- **Security:** `SecureBootModel = Disabled`, `Vault = Optional`, `csr-active-config = 03080000`.

## boot-args

`-v -lilubetaall keepsyms=1 debug=0x100 msgbuf=1048576 alcid=11 ipc_control_port_options=0 -nokcmismatchpanic npci=0x3000 -amfipassbeta`

This is the config that **booted Tahoe after the patch**. I added `-amd_no_dgpu_accel` for the installation and removed it from CachyOS after the patch. The 11 AMD `Kernel > Block` entries remain enabled: OpenCore reported `Not Found` and the AMD kexts loaded. See [chapter 3](03-install.md#5-drop-the-install-settings).

| Arg | Why |
|---|---|
| `npci=0x3000` | Needed on X79 to get past PCI configuration |
| `-amd_no_dgpu_accel` | **Install only:** I added it to reach the login screen and work via SSH; I removed it from CachyOS after the Polaris patch. Not included in the published config ([see](03-install.md#5-drop-the-install-settings)) |
| `-amfipassbeta` | AMFIPass on macOS versions it doesn't declare (Tahoe), as in miramwh's EFI |
| `-lilubetaall` | Kexts on undeclared macOS versions |
| `ipc_control_port_options=0` | Root-patch compatibility |
| `-v keepsyms=1 debug=0x100 msgbuf=1048576` | Debugging: no reboot on panic, readable symbols |
