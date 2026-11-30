# 6. Known issues

[Español](../es/06-problemas-conocidos.md) · [Index](../../README.md)

| # | Issue | Status |
|---|---|---|
| 1 | RX 580 only Metal 2 (Monterey drivers via OCLP, non-AVX2 CPU) | ⚠️ Works; that's the ceiling on Sonoma without AVX2 |
| 2 | "About > Memory" shows inconsistent slots, warnings and "1 MHz" | ✅ Fixed (attempt 3, included in the EFI) |
| 3 | Whole system slow (typing, opening apps, loading icons) | ✅ Two causes: `UpdateBrainService` ([3](#3-general-slowness-updatebrainservice)) and CPU stuck at 1.2 GHz ([5](#5-cpu-stuck-at-12-ghz-no-turbo)) |
| 4 | WindowServer ~60 % CPU on an almost idle desktop | 🔍 Re-measure with the CPU at full speed |
| 5 | CPU stuck at ~1.2 GHz even under load (no turbo) | ✅ Fixed: our own `SSDT-PM` for the E5-2650 v2 |
| 6 | SATA II disks time out | ✅ Fixed on Tahoe; untested on Sonoma ([6](#6-sata-ii-disks-fixed-on-tahoe)) |

## 1. RX 580 on Metal 2

On Sonoma, Apple's AMD drivers use AVX2 and the E5-2650 v2 lacks it. OCLP (non-AVX2) installs Monterey's Polaris drivers: `AMDRadeonX4000` 4.0.8 loads with the `AMDMTLBronzeDriver` Metal plugin, 8 GB VRAM, **Metal 2**. This is real hardware acceleration (`AMDRadeonX4000_AMDEllesmereGraphicsAccelerator`), not software rendering.

Checked at idle: GPU at 7–12 %, core ~1400 MHz, memory clock goes from 300 to 1000 MHz under load, 42–44 °C. Metal 3 is left for Tahoe with miramwh's patch.

## 2. Memory in "About This Mac"

**Cosmetic only**: RAM runs at 1600 MHz on 4 channels (Linux/EDAC: channels 1 and 3, 2 DIMMs each; macOS `system_profiler` shows the 4 Samsung `M393B1K70BH1-CH9` at 1600 MHz).

**Cause:** with `MacPro7,1`, macOS draws a 2019 Mac Pro, which has **12 slots** (`DIMM 1`…`DIMM 12`). The original config declared 4 devices with the board's names (`Node0_Dimm0..3`) and macOS couldn't place them: it said "3 slots with 4 populated" and flagged slot 3 as a non-recommended configuration.

| Attempt | Empty slots | Result |
|---|---|---|
| 1 | 12 slots, empties with `Size = 0` | 12 slots, but *"more memory than the maximum limit… only one module will be used"* |
| 2 | `Size = 1`, `Speed = 1`, `EmptyDIMM` (Dortania) | No warnings, all green, but the header says **"1 MHz DDR3"** |
| 3 | `Size = 1`, `Speed = 1600`, `EmptyDIMM` | ✅ Shows "1600 MHz DDR3", no warnings |

In attempt 2, About takes the speed from the first slot (DIMM 1, empty), hence 1 MHz. Attempt 3 config (`PlatformInfo > Memory > Devices`, with `CustomMemory = true`):

```
DIMM 3, 5, 8, 10                = Samsung M393B1K70BH1-CH9, 8192 MB, 1600 MHz
DIMM 1, 2, 4, 6, 7, 9, 11, 12   = EmptyDIMM, Size 1, Speed 1600
DeviceLocator = "DIMM N", BankLocator = "Bank N"
```

The "12 slots populated" text can't be removed while empties have `Size > 0`, and `Size = 0` brings back attempt 1's warning. The only alternative is `CustomMemory = false`, which hides the Memory tab.

> The EFI in this branch now carries attempt 3's config.

## 3. General slowness: UpdateBrainService

**Symptom:** lag when typing, opening apps and loading icons. It looks like a graphics problem, but it isn't.

> This was the first of two causes. With `UpdateBrainService` stopped the lag improved but didn't go away: the other cause was the CPU running at 1.2 GHz ([issue 5](#5-cpu-stuck-at-12-ghz-no-turbo)).

**Cause:** automatic update checking was still on even though `softwareupdate --schedule off` had been run post-install. `com.apple.MobileSoftwareUpdate.UpdateBrainService` (root) had been running for **2 h 22 min at 266–289 % CPU**, almost 3 of the 8 cores, with 3 pending updates. Load average was around 9.

**Fix:**

```bash
sudo killall com.apple.MobileSoftwareUpdate.UpdateBrainService
sudo softwareupdate --schedule off
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticCheckEnabled -bool false
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticDownload -bool false
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate CriticalUpdateInstall -bool false
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate ConfigDataInstall -bool false
```

And turn everything off in **Settings > General > Software Update > Automatic Updates**.

**Check:** `softwareupdate --schedule` → *Automatic checking for updates is turned off*; `pgrep -fl UpdateBrainService` returns nothing.

| Measurement | Before | After |
|---|---|---|
| `UpdateBrainService` | 266–289 % | not running |
| Load (1 min) | ~9 | 4.5 and dropping |
| WindowServer | 72 % | 60 % |
| kernel_task | 25 % | 12 % |

## 4. High WindowServer

**Measured:** steady ~60 % CPU (5 samples: 59–61 %) with Safari and Hermes open. Over 4 h 36 min uptime it has used 33 min of CPU, ~12 % on average.

**Ruled out:**
- **Software rendering:** it uses the AMD accelerator and the Bronze Metal plugin.
- **GPU or display errors:** WindowServer logs only show window state changes and ~21 shader compiles in 30 min. `MTLCompilerService` at 0 %.
- **Disk and indexing:** PM9A1 at PCIe 3.0 x4 (8 GT/s), TRIM on, SMART *Verified*, 51 GB free; no idle I/O and no NVMe errors in the log. Spotlight (`mds`) at ~3 %. `Sealed: Broken` is expected after OCLP root patches.
- **Transparency:** the RX 580 has plenty of headroom; it stays on.

**Current hypothesis:** WindowServer composites what other apps redraw. In the same sample, one Safari tab (`WebKit`) used ~54 %, another ~21 % and Hermes' renderer ~44 %; WindowServer logged ~67,000 wakeups.

**Pending test:** these measurements were taken with the CPU at 1.2 GHz ([issue 5](#5-cpu-stuck-at-12-ghz-no-turbo)), so they must be repeated. Quit Safari and minimise Hermes for ~20 s, then measure WindowServer.
- Below ~15 %: the system is fine; it's the cost of those apps on Metal 2.
- Still ~60 % with nothing open: check display/driver. The monitor (LE22H160, HDMI, 1920×1080 at 60 Hz) runs a **30-bit (ARGB2101010)** framebuffer; next step would be forcing 8 bits per channel from the EFI and checking the HDMI mode.

## 5. CPU stuck at 1.2 GHz (no turbo)

**Symptom:** same as issue 3 (lag when typing, opening apps and loading icons), still there after stopping `UpdateBrainService`. **It wasn't the GPU: it was the CPU**, running at less than half its base clock.

**How it was measured (no sudo):** a C program with a loop of dependent `add`s (1 per cycle) divided by wall-clock time. The TSC is useless for this since it always ticks at the nominal clock; it was checked at 2.600 GHz against the system clock, so the measurement is reliable.

| Loaded threads | Original (with `esc-SSDT-PLUG`) | Without `esc-SSDT-PLUG` | With `SSDT-PM-2650v2` |
|---|---|---|---|
| 1 | 1.08–1.17 GHz | 1.14–1.20 GHz | **3.11 GHz** |
| 2–4 | — | — | **2.95 GHz** |
| 8 | 1.10 GHz | 1.09 GHz | **2.91 GHz** |
| 16 | 0.91 GHz | 0.91 GHz | **2.48 GHz** |

With 16 threads the figure is per thread: each core splits its capacity between 2 threads (Hyper-Threading), so the core runs faster than it suggests. The 3.4 GHz turbo is single-core with the rest idle.

**Cause:** Ivy Bridge-EP doesn't use XCPM (`machdep.xcpm.mode: 0`). Its power manager is `AppleIntelCPUPowerManagement` (reinstalled by OCLP), which expects tables in Apple's format. The firmware `CpuPm` table does declare the frequencies (`_PSS` from 1200 to 2600 MHz plus one turbo entry at 2601 MHz, multiplier 34), but it folds all turbo into a single entry and doesn't use Apple's names. Result: macOS kept the CPU at the lowest P-state. The kernel log shows `X86PlatformPlugin::publishACPIStates - Failed to get max non-turbo PState. Set max non-turbo PState to default value 1`.

**What wasn't enough:**
- **Dropping `esc-SSDT-PLUG.aml`** (`plugin-type = 1`, from esctech's EFI): the CPU stayed at 1.2 GHz. With `MacPro7,1`, `X86PlatformPlugin` loads anyway.
- **The BIOS:** `Turbo Mode` was already on, power limits on auto and `Energy Performance` on *Performance*. `pmset -g therm` showed no limit (`CPU_Speed_Limit = 100`).

**Fix:** an `SSDT-PM` generated with [ssdtPRGen.sh](https://github.com/Piker-Alpha/ssdtPRGen.sh) 21.5 for the exact E5-2650 v2.

```bash
git clone --depth 1 https://github.com/Piker-Alpha/ssdtPRGen.sh
cd ssdtPRGen.sh && chmod +x ssdtPRGen.sh
TERM=xterm ./ssdtPRGen.sh -p 'E5-2650 v2' -b Mac-F60DEB81FF30ACF6 -c 0   # writes ~/Library/ssdtPRGen/ssdt.dsl
# edit ssdt.dsl: "plugin-type", One  ->  "plugin-type", Zero
unzip Tools/iasl.zip -d Tools/iasl
Tools/iasl/iasl -p SSDT-PM-2650v2.aml ~/Library/ssdtPRGen/ssdt.dsl
```

- **`-b Mac-F60DEB81FF30ACF6`** (MacPro6,1): ssdtPRGen rejects the MacPro7,1 board-id for an Ivy Bridge. The board-id is only used for that check; the SMBIOS stays `MacPro7,1`.
- **`plugin-type` set to `Zero`:** 1 enables the modern CPU manager (XCPM/`X86PlatformPlugin`), which doesn't fit Ivy Bridge.
- **What it declares:** `APSS` with 23 frequencies from 1200 to 3400 MHz (8 turbo, 2700–3400), `APLF`/`APSN` and `ACST` with C1, C3 and C6, on `\_SB.SCK0.C000` to `C00F`.
- **Coexists with the firmware `CpuPm`:** it uses Apple's names (`APSS`, `ACST`), not `_PSS`/`_CST`, so no table needs deleting.
- Source: [`EFI/OC/ACPI/src/SSDT-PM-E5-2650v2.dsl`](../../EFI/OC/ACPI/src/SSDT-PM-E5-2650v2.dsl). `esc-SSDT-PLUG.aml` was removed from the EFI.

> **With a different CPU you must regenerate it.** esctech's `SSDT-PM.aml` doesn't fit: it's built for an E5-1650 v2 (its header says `target processor: E5-1650 v2`).

## 6. SATA II disks (fixed on Tahoe)

On Tahoe the HDDs on the SATA II ports hit `IOAHCIBlockStorage` timeouts and I couldn't create a RAID. I fixed it with **Aggressive Link Power Management disabled in the BIOS** plus `CtlnaAHCIPort.kext` with a personality for the X79/C602 SATA controller (`pci8086,1d02`), limited to Darwin 25. Details are on the [`tahoe` branch](https://github.com/exo273/x79-opencore-efi/blob/tahoe/docs/en/06-known-issues.md#6-sata-ii-disks-timeouts-and-no-raid).

**I didn't test it on Sonoma**, and this EFI doesn't include that kext.
