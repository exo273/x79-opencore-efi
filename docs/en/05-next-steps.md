# 5. Next steps

[Español](../es/05-proximos-pasos.md) · [Index](../../README.md)

- [x] **RX 580 acceleration on Sonoma:** OCLP (non-AVX2) root patches + drop `-amd_no_dgpu_accel` → Metal 2, 8 GB VRAM.
- [x] **General slowness:** it was `UpdateBrainService` at ~280 % CPU; all automatic updates turned off ([details](06-known-issues.md#3-general-slowness-updatebrainservice)).
- [x] **CPU at 1.2 GHz / turbo:** our own `SSDT-PM` for the E5-2650 v2 (ssdtPRGen, `plugin-type = 0`) → 3.1 GHz single-thread, ~2.9 GHz on 8 threads ([details](06-known-issues.md#5-cpu-stuck-at-12-ghz-no-turbo)).
- [x] **"1 MHz" memory:** attempt 3 (empty slots with `Speed = 1600`) confirmed and included in the EFI.
- [ ] **WindowServer ~60 %:** re-measure now that the CPU runs at full speed, with Safari and Hermes closed; if it doesn't drop, try an 8-bit framebuffer and the HDMI mode ([details](06-known-issues.md#4-high-windowserver)).
- [ ] Try `CpuTSCSync` (Yaming 1.5.3, esctech's) instead of VoodooTSCSync.
- [ ] Check that the `SSDT-PM` C3/C6 idle states work (idle power and temperature).
- [ ] Full USB map (USBToolBox); check audio/Ethernet.
- [ ] Test the SATA II disks on Sonoma with ALPM disabled (Tahoe also needed `CtlnaAHCIPort`).
- [ ] Move the EFI to the PM9A1 ESP.
- [ ] **Tahoe 26 (25G241)** per miramwh: matching KDK (KdkSupportPkg), his 6 non-monotonic patches for 25.6.0, then the AVX2 patch.
