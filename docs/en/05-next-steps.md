# 5. Next steps

[Español](../es/05-proximos-pasos.md) · [Index](../../README.md)

- [ ] **RX 580 acceleration on Sonoma:** remove `-amd_no_dgpu_accel` after installing and don't use OCLP root patches ([steps](03-install.md#remove--amd_no_dgpu_accel-after-installing)). Card confirmed as 2304 SP Polaris (36 CU). *Under test.*
- [ ] Try `CpuTSCSync` (Yaming 1.5.3, esctech's) instead of VoodooTSCSync.
- [ ] Generate an `SSDT-PM` for the E5-2650 v2 (power management / turbo).
- [ ] Full USB map (USBToolBox); check audio/Ethernet.
- [ ] Move the EFI to the PM9A1 ESP.
- [ ] **Tahoe 26 (25G241)** per miramwh: matching KDK (KdkSupportPkg), his 6 non-monotonic patches for 25.6.0, then the AVX2 patch.
