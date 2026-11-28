# 6. Known issues

[Español](../es/06-problemas-conocidos.md) · [Index](../../README.md)

| # | Issue | Status |
|---|---|---|
| 1 | RX 580 only Metal 2 (Monterey drivers via OCLP, non-AVX2 CPU) | ⚠️ Works; that's the ceiling on Sonoma without AVX2 |
| 2 | "About > Memory" shows inconsistent slots, warnings and "1 MHz" | 🧪 Third attempt under test |
| 3 | Whole system slow (typing, opening apps, loading icons) | ✅ Cause found: `UpdateBrainService` |
| 4 | WindowServer ~60 % CPU on an almost idle desktop | 🔍 Being diagnosed |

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
| 3 | `Size = 1`, `Speed = 1600`, `EmptyDIMM` | 🧪 Under test: should say "1600 MHz DDR3" |

In attempt 2, About takes the speed from the first slot (DIMM 1, empty), hence 1 MHz. Attempt 3 config (`PlatformInfo > Memory > Devices`, with `CustomMemory = true`):

```
DIMM 3, 5, 8, 10                = Samsung M393B1K70BH1-CH9, 8192 MB, 1600 MHz
DIMM 1, 2, 4, 6, 7, 9, 11, 12   = EmptyDIMM, Size 1, Speed 1600
DeviceLocator = "DIMM N", BankLocator = "Bank N"
```

The "12 slots populated" text can't be removed while empties have `Size > 0`, and `Size = 0` brings back attempt 1's warning. The only alternative is `CustomMemory = false`, which hides the Memory tab.

> The EFI in this branch still carries the original 4-module config. It will be updated once attempt 3 is confirmed.

## 3. General slowness: UpdateBrainService

**Symptom:** lag when typing, opening apps and loading icons. It looks like a graphics problem, but it isn't.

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

**Pending test:** quit Safari and minimise Hermes for ~20 s, then measure WindowServer.
- Below ~15 %: the system is fine; it's the cost of those apps on Metal 2.
- Still ~60 % with nothing open: check display/driver. The monitor (LE22H160, HDMI, 1920×1080 at 60 Hz) runs a **30-bit (ARGB2101010)** framebuffer; next step would be forcing 8 bits per channel from the EFI and checking the HDMI mode.
