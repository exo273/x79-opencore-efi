# 5. Next steps

[Español](../es/05-proximos-pasos.md) · [Index](../../README.md)

- [x] **RX 580 acceleration on Sonoma:** OCLP (non-AVX2) root patches + drop `-amd_no_dgpu_accel` → Metal 2, 8 GB VRAM.
- [ ] **Graphics performance:** Metal 2 feels slow. Investigate (resolution/HiDPI, `agdpmod=pikera`, SMBIOS, GPU power profile, Metal 3 via miramwh's patch on Tahoe).
- [ ] Try `CpuTSCSync` (Yaming 1.5.3, esctech's) instead of VoodooTSCSync.
- [ ] Generate an `SSDT-PM` for the E5-2650 v2 (power management / turbo).
- [ ] Full USB map (USBToolBox); check audio/Ethernet.
- [ ] Move the EFI to the PM9A1 ESP.
- [ ] **Tahoe 26 (25G241)** per miramwh: matching KDK (KdkSupportPkg), his 6 non-monotonic patches for 25.6.0, then the AVX2 patch.
