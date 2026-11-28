# 6. Known issues

[Español](../es/06-problemas-conocidos.md) · [Index](../../README.md)

| # | Issue | Status |
|---|---|---|
| 1 | RX 580 only Metal 2 (Monterey drivers via OCLP, non-AVX2 CPU), feels slow | ⚠️ Works; performance to investigate |
| 2 | "About > Memory" shows inconsistent slots and a "not recommended configuration" warning | 🧪 Fix under test |

## 2. Memory in "About This Mac"

**Symptom:** 32 GB detected, but it says the Mac has **3 slots** with 4 populated, and flags slot 3 with "the modules are not in a recommended configuration".

**Cause:** with `MacPro7,1`, macOS draws a 2019 Mac Pro, which has **12 slots** (`DIMM 1`…`DIMM 12`). `PlatformInfo > Memory` only declared 4 devices using the board's names (`Node0_Dimm0..3`), so macOS can't place them. Cosmetic only: RAM runs at 1600 MHz on 4 channels (Linux/EDAC: channels 1 and 3, 2 DIMMs each).

**Fix:** declare all 12 Mac Pro slots with Apple's names, putting the 4 modules where Apple recommends for 4 DIMMs (**3, 5, 8 and 10**); the other 8 with `Size = 0`. `CustomMemory = true` and the real module data (Samsung `M393B1K70BH1-CH9`, 8 GB, DDR3 ECC RDIMM, 1600 MHz) are kept.

```
DIMM 3  = 8192 MB    DIMM 5  = 8192 MB
DIMM 8  = 8192 MB    DIMM 10 = 8192 MB
DIMM 1, 2, 4, 6, 7, 9, 11, 12 = empty (Size 0)
```

**First attempt result (empty slots with `Size = 0`):** it now shows 12 slots and 4 modules, but says *"Your Mac has more memory than the maximum limit… only one module will be used"*. macOS needs **a device in all 12 slots**: per Dortania, empty ones get `Size = 1` and `Speed = 1` (and `PartNumber/SerialNumber = EmptyDIMM`). Second attempt under test.

Alternative: `CustomMemory = false` (macOS hides the Memory tab).
