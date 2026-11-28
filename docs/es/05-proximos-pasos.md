# 5. Próximos pasos

[English](../en/05-next-steps.md) · [Índice](../../README.md)

- [ ] **Aceleración de la RX 580 en Sonoma:** quitar `-amd_no_dgpu_accel` tras instalar y no usar root patches de OCLP ([pasos](03-instalacion.md#quitar--amd_no_dgpu_accel-después-de-instalar)). Tarjeta confirmada como Polaris 2304 SP (36 CU). *En prueba.*
- [ ] Probar `CpuTSCSync` (Yaming 1.5.3, la de esctech) en lugar de VoodooTSCSync.
- [ ] Generar `SSDT-PM` para el E5-2650 v2 (gestión de energía/turbo).
- [ ] Mapa USB completo (USBToolBox) y revisar audio/Ethernet.
- [ ] Mover la EFI a la ESP del PM9A1.
- [ ] **Tahoe 26 (25G241)** según miramwh: KDK correspondiente (KdkSupportPkg), sus 6 parches non-monotonic para 25.6.0, y después el parche AVX2.
