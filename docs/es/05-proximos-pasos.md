# 5. Próximos pasos

[English](../en/05-next-steps.md) · [Índice](../../README.md)

- [x] **Aceleración de la RX 580 en Sonoma:** root patches de OCLP (non-AVX2) + quitar `-amd_no_dgpu_accel` → Metal 2, 8 GB VRAM.
- [x] **Lentitud general:** era `UpdateBrainService` con ~280 % de CPU; se apagaron todas las actualizaciones automáticas ([detalle](06-problemas-conocidos.md#3-lentitud-general-updatebrainservice)).
- [ ] **WindowServer ~60 %:** medir con Safari y Hermes cerrados; si no baja, probar framebuffer de 8 bits y modo HDMI ([detalle](06-problemas-conocidos.md#4-windowserver-alto)).
- [ ] **Memoria "1 MHz":** confirmar el intento 3 (ranuras vacías con `Speed = 1600`) y pasarlo a la EFI de esta rama.
- [ ] Probar `CpuTSCSync` (Yaming 1.5.3, la de esctech) en lugar de VoodooTSCSync.
- [ ] Generar `SSDT-PM` para el E5-2650 v2 (gestión de energía/turbo).
- [ ] Mapa USB completo (USBToolBox) y revisar audio/Ethernet.
- [ ] Mover la EFI a la ESP del PM9A1.
- [ ] **Tahoe 26 (25G241)** según miramwh: KDK correspondiente (KdkSupportPkg), sus 6 parches non-monotonic para 25.6.0, y después el parche AVX2.
