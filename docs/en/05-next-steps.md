# 5. Next steps

[Español](../es/05-proximos-pasos.md) · [Index](../../README.md)

- [x] **RX 580 acceleration on Sonoma:** OCLP (non-AVX2) root patches + drop `-amd_no_dgpu_accel` → Metal 2, 8 GB VRAM.
- [x] **General slowness:** it was `UpdateBrainService` at ~280 % CPU; all automatic updates turned off ([details](06-known-issues.md#3-general-slowness-updatebrainservice)).
- [ ] **WindowServer ~60 %:** measure with Safari and Hermes closed; if it doesn't drop, try an 8-bit framebuffer and the HDMI mode ([details](06-known-issues.md#4-high-windowserver)).
- [ ] **"1 MHz" memory:** confirm attempt 3 (empty slots with `Speed = 1600`) and move it into this branch's EFI.
- [ ] Try `CpuTSCSync` (Yaming 1.5.3, esctech's) instead of VoodooTSCSync.
- [ ] Generate an `SSDT-PM` for the E5-2650 v2 (power management / turbo).
- [ ] Full USB map (USBToolBox); check audio/Ethernet.
- [ ] Move the EFI to the PM9A1 ESP.
- [ ] **Tahoe 26 (25G241)** per miramwh: matching KDK (KdkSupportPkg), his 6 non-monotonic patches for 25.6.0, then the AVX2 patch.
