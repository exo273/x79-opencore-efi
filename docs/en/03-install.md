# 3. From Sonoma to Tahoe 26.7.3

[Español](../es/03-instalacion.md) · [Index](../../README.md)

Tahoe is **not a clean install**: you upgrade a working Sonoma. This is miramwh's route ([Tahoe guide](https://github.com/miramwhr-create/MacHackvery/blob/main/docsmiramwh26)), adapted to this board and to **26.7.3 (25G342)** instead of 26.7.1 (25G241).

> [!IMPORTANT]
> You need Sonoma working with the EFI from the [`sonoma` branch](https://github.com/exo273/x79-opencore-efi/tree/sonoma) first (16 threads, acceleration, SSH). There is no way back to Sonoma without a backup.

## Patch compatibility on 26.7.3

miramwh's 6 non-monotonic patches were made for 25G241. They were checked against the x86_64 kernels in the KDKs for 25G241, 25G332 and 25G342 (all Darwin 25.6.0). The 25G342 kernel and IOPCIFamily binary are byte-for-byte identical to 25G332; 25G241 uses a different xnu (`…700.19~2` vs `…701.48~2`):

| Patch | 25G241 | 25G332 | 25G342 |
|---|---|---|---|
| `quantum_expire`, `check_monotonic`, `thread_unblock`, `block_reason1`, `block_reason2`, `thread_dispatch` | 1 match each | 1 match each (shifted by `0x300`) | 1 match each (same as 25G332) |
| IOPCIFamily Sonoma+ (`4584e4754b`) | 2 | 2 | 2 |

OpenCore matches bytes, not offsets, so the patches apply as they are. The only thing pinned to 25G241 was the check in `nonmonotomic.sh`.

## 1. Prepare (on Sonoma)

1. **Back up** the `macOS` volume (Time Machine or a clone to another disk) and the USB EFI.
2. **SSH** on and a phone with Termius on the same network. During the install and the patch there is no acceleration, and the desktop may be very slow or black.
3. **Downloads** (check the sha256):

   | File | Source | sha256 |
   |---|---|---|
   | macOS Tahoe 26.7.3 (25G342) installer | `softwareupdate --fetch-full-installer --full-installer-version 26.7.3` (~18 GB) | — (Apple-signed) |
   | `Kernel_Debug_Kit_26.7.3_build_25G342.dmg` | [KdkSupportPkg 25G342](https://github.com/dortania/KdkSupportPkg/releases/tag/25G342) | `219f27c7e039b6ab3426496e0d5852d55a31d00b3d3984d855cba04377c5dba0` |
   | `manual.amd.polaris.patch.26V2.py` | [MacHackvery, release EVERYONE](https://github.com/miramwhr-create/MacHackvery/releases/tag/EVERYONE) | `f857807abe6b33b169a9abee4ab7d10dbc43c88838d068ada52716febff5ac26` |
   | `Universal-Binaries.dmg` | [PatcherSupportPkg](https://github.com/dortania/PatcherSupportPkg/releases/latest) | — |

   ```bash
   cd ~/Downloads
   curl -fLO https://github.com/miramwhr-create/MacHackvery/releases/download/EVERYONE/manual.amd.polaris.patch.26V2.py
   curl -fLO https://github.com/dortania/KdkSupportPkg/releases/download/25G342/Kernel_Debug_Kit_26.7.3_build_25G342.dmg
   curl -fL https://github.com/dortania/PatcherSupportPkg/releases/latest/download/Universal-Binaries.dmg -o Universal-Binaries.dmg
   shasum -a 256 manual.amd.polaris.patch.26V2.py Kernel_Debug_Kit_26.7.3_build_25G342.dmg
   ```
4. Space: the installer takes ~18 GB and the upgrade needs a lot more. Keep **at least 40 GB free**.

## 2. Tahoe EFI

This branch's `config.plist` is the Sonoma one plus the Tahoe additions ([details](02-efi.md#what-tahoe-adds)). Everything new is limited to Darwin 25, so **Sonoma boots the same with it**, except that `-amd_no_dgpu_accel` turns its acceleration off.

1. Copy `config.plist` to the USB EFI (with your SMBIOS).
2. Boot Sonoma once with it. If it reaches the desktop, the EFI is fine.

Don't run the original `nonmonotomic.sh`: the 6 patches are already in the config and the script would duplicate them (it also only accepts 25G241). For another EFI there is the adapted [`docs/scripts/nonmonotomic-tahoe.sh`](../scripts/nonmonotomic-tahoe.sh), which accepts 25G241, 25G332 and 25G342 and doesn't duplicate.

## 3. Upgrade

```bash
sudo "/Applications/Install macOS Tahoe.app/Contents/Resources/startosinstall" --agreetolicense --nointeraction
```

Keep **all cores and Hyper-Threading enabled in BIOS** during the upgrade. On every reboot pick the `macOS Installer` entry in OpenCore until it disappears. `-v` shows progress on screen.

## 4. First Tahoe boot and Polaris patch

[miramwh's guide](https://github.com/miramwhr-create/MacHackvery/blob/main/docsmiramwh26) separates installing Tahoe (stage 2) from preparing the system and applying patches over SSH (stage 3). In stage 3 it mentions booting with one core enabled in BIOS before running `nonmonotomic.sh`. **That does not mean installing Tahoe with one core.** Our EFI already includes the six Darwin 25.6.0 non-monotonic patches, checked against the 25G342 kernel: we will try the first boot with **all cores (16 threads)**, without running the script again. This boot has not yet been tested on Tahoe; if it panics, inspect the OpenCore log first and stop before changing BIOS settings. Keep `-amd_no_dgpu_accel` until the Polaris patch completes.

1. Boot Tahoe and, over SSH from the phone, check the version:
   ```bash
   sw_vers; uname -r          # 26.7.3 / 25G342, Darwin 25.6.0
   ```
2. Install the KDK:
   ```bash
   hdiutil attach ~/Downloads/Kernel_Debug_Kit_26.7.3_build_25G342.dmg
   sudo installer -pkg "/Volumes/Kernel Debug Kit/KernelDebugKit.pkg" -target /
   ls /Library/Developer/KDKs/      # KDK_26.7.3_25G342.kdk
   ```
3. Polaris patch (macOS 26 only; needs the matching KDK, relaxed SIP `03080000` and a sealed root volume):
   ```bash
   sudo python3 ~/Downloads/manual.amd.polaris.patch.26V2.py --check   # changes nothing
   sudo python3 ~/Downloads/manual.amd.polaris.patch.26V2.py
   ```
   If it fails, the script reverts the snapshot by itself.

## 5. Drop the install settings

Only if the patch ended with `RESULT: completed with no errors`:

1. In `config.plist`:
   - **Boot-args:** remove `-amd_no_dgpu_accel`. **Keep `npci=0x3000` and `-amfipassbeta`.**
   - **`Kernel > Block`:** disable (`Enabled = false`) the 11 `Tahoe install: exclude AMD stack…` entries. miramwh labels them "temporarily without the AMD stack, until the Metal patch": the patch installs `AMDRadeonX4000`, and while they are on, OpenCore excludes it.
2. BIOS: **keep all cores** and Hyper-Threading.
3. OpenCore: **Space → Reset NVRAM** once, then boot.
4. Check:
   ```bash
   system_profiler SPDisplaysDataType | grep -iE "metal|vram|chipset"
   sysctl -n hw.ncpu      # 16
   ```

## If something goes wrong

| Situation | What to do |
|---|---|
| Doesn't boot after the patch | Put `-amd_no_dgpu_accel` back and re-enable the `Kernel > Block` entries; over SSH: `sudo bless --mount / --bootefi --last-sealed-snapshot && sudo reboot` |
| `Non-monotonic time` panic | Check in `opencore-*.txt` that the 6 `Tahoe 25.6.0 non-monotonic` patches applied (`success`) and that the build is 25G342 |
| You want Sonoma back | Only by restoring the step 1 backup |

## After installing

- Turn automatic updates off again (commands in [chapter 3 of the `sonoma` branch](https://github.com/exo273/x79-opencore-efi/blob/sonoma/docs/en/03-install.md#post-install-from-a-phone-over-ssh)). An update to another build leaves the 25.6.0-pinned patches behind.
- Measure the CPU clock ([issue 5](06-known-issues.md#5-cpu-stuck-at-12-ghz-no-turbo)): the `SSDT-PM` should still give ~3.1 GHz single-thread.
