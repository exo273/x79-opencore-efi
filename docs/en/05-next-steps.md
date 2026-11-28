# 5. Next steps

[Español](../es/05-proximos-pasos.md) · [Index](../../README.md)

- [ ] **RX 580 acceleration.** OCLP (non-AVX2) does not enable it on Sonoma. To check: drop `-amd_no_dgpu_accel`, WhateverGreen/`agdpmod`, whether the card is a 2304 SP Polaris (per miramwh, a flashed 2048 SP "580" won't work), and miramwh's manual Polaris patch (`manual.amd.polaris.patch.v8.py`, needs the KDK).
- [ ] Try `CpuTSCSync` (Yaming 1.5.3, esctech's) instead of VoodooTSCSync.
- [ ] Generate an `SSDT-PM` for the E5-2650 v2 (power management / turbo).
- [ ] Full USB map (USBToolBox); check audio/Ethernet.
- [ ] Move the EFI to the PM9A1 ESP.
- [ ] **Tahoe 26 (25G241)** per miramwh: matching KDK (KdkSupportPkg), his 6 non-monotonic patches for 25.6.0, then the AVX2 patch.
