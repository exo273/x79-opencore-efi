# 5. Próximos pasos

[English](../en/05-next-steps.md) · [Índice](../../README.md)

- [ ] **Aceleración de la RX 580.** OCLP (non-AVX2) no la habilita en Sonoma. Revisar: quitar `-amd_no_dgpu_accel`, WhateverGreen/`agdpmod`, que la tarjeta sea Polaris 2304 SP (miramwh: una 580 de 2048 SP flasheada no funciona), y el parche manual Polaris de miramwh (`manual.amd.polaris.patch.v8.py`, requiere KDK).
- [ ] Probar `CpuTSCSync` (Yaming 1.5.3, la de esctech) en lugar de VoodooTSCSync.
- [ ] Generar `SSDT-PM` para el E5-2650 v2 (gestión de energía/turbo).
- [ ] Mapa USB completo (USBToolBox) y revisar audio/Ethernet.
- [ ] Mover la EFI a la ESP del PM9A1.
- [ ] **Tahoe 26 (25G241)** según miramwh: KDK correspondiente (KdkSupportPkg), sus 6 parches non-monotonic para 25.6.0, y después el parche AVX2.
