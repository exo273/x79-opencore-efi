# 3. From Sonoma to Tahoe 26.7.3

[Español](../es/03-instalacion.md) · [Index](../../README.md)

Tahoe is **not a clean install**: I upgraded a working Sonoma. This is miramwh's route ([Tahoe guide](https://github.com/miramwhr-create/MacHackvery/blob/main/docsmiramwh26)), adapted to this board and to **26.7.3 (25G342)** instead of 26.7.1 (25G241).

> [!IMPORTANT]
> You need Sonoma working with the EFI from the [`sonoma` branch](https://github.com/exo273/x79-opencore-efi/tree/sonoma) first (16 threads, acceleration, SSH). Without a backup there is no way back to Sonoma.

## Patch compatibility on 26.7.3

miramwh's 6 non-monotonic patches were made for 25G241. I checked them against the x86_64 kernels in the KDKs for 25G241, 25G332 and 25G342 (all Darwin 25.6.0). The 25G342 kernel and IOPCIFamily binary are byte-for-byte identical to 25G332; 25G241 uses a different xnu (`…700.19~2` vs `…701.48~2`):

| Patch | 25G241 | 25G332 | 25G342 |
|---|---|---|---|
| `quantum_expire`, `check_monotonic`, `thread_unblock`, `block_reason1`, `block_reason2`, `thread_dispatch` | 1 match each | 1 match each (shifted by `0x300`) | 1 match each (same as 25G332) |
| IOPCIFamily Sonoma+ (`4584e4754b`) | 2 | 2 | 2 |

OpenCore matches bytes, not offsets, so the patches apply as they are. The only thing pinned to 25G241 was the check in `nonmonotomic.sh`.

## 1. Prepare (on Sonoma)

1. **Back up recommended** for the `macOS` volume and the USB EFI. For this run I backed up the EFI but did not make a full Sonoma system backup: I had no simple way back to the previous OS.
2. **SSH** on and a phone with Termius on the same network. During the install and the patch there is no acceleration, and the desktop may be very slow or black.
3. **Prepare SSH before upgrading**: Tahoe's unaccelerated desktop was effectively unusable for me. I **downloaded the patch files over SSH after reaching Tahoe's login screen**; see step 4 for commands and hashes.
4. Space: the installer takes ~18 GB. This upgrade started with ~32.5 GB free in the APFS container and Software Update completed it. **40 GB was a recommended margin, not an official requirement.**

## 2. Tahoe EFI

This branch's `config.plist` is **the config that booted patched Tahoe**: I derived it from the Sonoma EFI ([details](02-efi.md#what-tahoe-adds)), without the install flag and with SMBIOS anonymized. I copied the USB's active config and verified it as `config-tahoe-FUNCIONA-polaris-26V2.plist`. Before upgrading I booted Sonoma once with the USB's `config-tahoe-26.7.3-instalar.plist` variant, which **did** carry `-amd_no_dgpu_accel`. Both variants remain on that USB, not in the repo.

Don't run the original `nonmonotomic.sh`: the 6 patches are already in the config and the script would duplicate them (it also only accepts 25G241). For another EFI there is the adapted [`docs/scripts/nonmonotomic-tahoe.sh`](../scripts/nonmonotomic-tahoe.sh), which accepts 25G241, 25G332 and 25G342 and doesn't duplicate.

## 3. Upgrade

I opened **System Settings > General > Software Update**, picked **macOS Tahoe 26.7.3 (25G342)** and ran the installer from the UI. I did **not** use `startosinstall`. The OPENCORE USB with the install variant stayed connected and I rebooted until the macOS login screen.

Keep **all cores and Hyper-Threading enabled in BIOS** during the upgrade. I didn't note which OpenCore entry I picked on each reboot, so I don't present it as an observed step.

## 4. First Tahoe boot and Polaris patch

[miramwh's guide](https://github.com/miramwhr-create/MacHackvery/blob/main/docsmiramwh26) separates installing Tahoe (stage 2) from applying patches over SSH (stage 3); the latter mentions booting with one core enabled in BIOS before running `nonmonotonic.sh`. **I did not install Tahoe with one core.** This EFI already included the six Darwin 25.6.0 non-monotonic patches, checked against the 25G342 kernel: Tahoe **booted on all 16 threads without changing BIOS settings**, and the OpenCore log recorded `Success` for all six patches. I did not run `nonmonotonic.sh` after installation. I kept `-amd_no_dgpu_accel` until the Polaris patch was done.

1. At the login screen, **don't try to work from the unaccelerated desktop**: it was effectively unusable for me. Connect over SSH from the phone. In that session I downloaded the three patch files into `~/Downloads` (I didn't use the USB copies):
   ```bash
   cd ~/Downloads
   curl -fLO https://github.com/miramwhr-create/MacHackvery/releases/download/EVERYONE/manual.amd.polaris.patch.26V2.py
   curl -fLO https://github.com/dortania/KdkSupportPkg/releases/download/25G342/Kernel_Debug_Kit_26.7.3_build_25G342.dmg
   curl -fL https://github.com/dortania/PatcherSupportPkg/releases/latest/download/Universal-Binaries.dmg -o Universal-Binaries.dmg
   shasum -a 256 manual.amd.polaris.patch.26V2.py Kernel_Debug_Kit_26.7.3_build_25G342.dmg
   ```
   Expected SHA-256 of the script: `f857807abe6b33b169a9abee4ab7d10dbc43c88838d068ada52716febff5ac26`; KDK: `219f27c7e039b6ab3426496e0d5852d55a31d00b3d3984d855cba04377c5dba0`. **I did not keep the SSH session's `shasum` output**; I verified those hashes on USB copies. After the reboot I checked macOS with `sw_vers` and `uname -r`: 26.7.3 (25G342, Darwin 25.6.0).
2. Install the KDK:
   ```bash
   hdiutil attach ~/Downloads/Kernel_Debug_Kit_26.7.3_build_25G342.dmg
   sudo installer -pkg "/Volumes/Kernel Debug Kit/KernelDebugKit.pkg" -target /
   ls /Library/Developer/KDKs/      # KDK_26.7.3_25G342.kdk
   ```
3. Run `--check` and then the Polaris patch over SSH (macOS 26 only; needs the matching KDK):
   ```bash
   sudo python3 ~/Downloads/manual.amd.polaris.patch.26V2.py --check   # changes nothing
   sudo python3 ~/Downloads/manual.amd.polaris.patch.26V2.py
   ```
   If it fails, stop and keep the script output and logs before attempting recovery; I did not test an automatic rollback here.

## 5. Drop the install settings

After running the patch I booted CachyOS, removed `-amd_no_dgpu_accel` from the EFI and booted Tahoe again. **I don't have the script's final output**; the loaded Polaris kexts and Metal 2 verify the result on this boot.

1. In `config.plist`:
   - **Boot-args:** remove `-amd_no_dgpu_accel`. **Keep `npci=0x3000` and `-amfipassbeta`.**
   - **`Kernel > Block`:** the 11 `Tahoe install: exclude AMD stack…` entries **stayed `Enabled = true`**. On this boot OpenCore reported `Not Found` for all 11, while `AMDSupport`, `AMDFramebuffer` and `AMDRadeonX4000` loaded and Metal 2 works. **They didn't need disabling**; don't change them without a separate test.
2. BIOS: **keep all cores** and Hyper-Threading.
3. I booted Tahoe without a Reset NVRAM; the effective boot-args no longer contain the flag.
4. Check:
   ```bash
   system_profiler SPDisplaysDataType | grep -iE "metal|vram|chipset"   # RX 580, 8 GB, Metal 2
   sysctl -n hw.ncpu      # 16
   ```
   `kmutil showloaded` confirms `AMDRadeonX4000` 4.0.8, `AMDSupport` and `AMDFramebuffer`; the `SSDT-PM` yields 3.21 GHz single-thread and 2.76 GHz on 8 threads.

## If something goes wrong

| Situation | What to do |
|---|---|
| Doesn't boot after the patch | Look at the OpenCore log and the saved patch output first. If removing the flag caused it, temporarily restore `-amd_no_dgpu_accel` (I did it from CachyOS; without Linux, from the OPENCORE USB). Do not run `bless --last-sealed-snapshot` blindly: identify and validate the snapshot before restoring it. |
| `Non-monotonic time` panic | Check in `opencore-*.txt` that the 6 `Tahoe 25.6.0 non-monotonic` patches applied (`success`) and that the build is 25G342 |
| You want Sonoma back | I didn't make a full Sonoma backup for this install; the backed-up EFI does not restore macOS |

## After installing

- Turn automatic updates off again (commands in [chapter 3 of the `sonoma` branch](https://github.com/exo273/x79-opencore-efi/blob/sonoma/docs/en/03-install.md#post-install-from-a-phone-over-ssh)). An update to another build leaves the 25.6.0-pinned patches behind.
- I already measured CPU frequency on Tahoe: ~3.21 GHz single-thread and ~2.76 GHz on 8 threads ([issue 5](06-known-issues.md#5-cpu-stuck-at-12-ghz-no-turbo)).
