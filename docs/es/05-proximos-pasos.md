# 5. Próximos pasos

[English](../en/05-next-steps.md) · [Índice](../../README.md)

- [x] **Aceleración de la RX 580 en Sonoma:** root patches de OCLP (non-AVX2) + quitar `-amd_no_dgpu_accel` → Metal 2, 8 GB VRAM.
- [x] **Lentitud general:** era `UpdateBrainService` con ~280 % de CPU; se apagaron todas las actualizaciones automáticas ([detalle](06-problemas-conocidos.md#3-lentitud-general-updatebrainservice)).
- [x] **CPU a 1,2 GHz / turbo:** `SSDT-PM` propio para el E5-2650 v2 (ssdtPRGen, `plugin-type = 0`) → 3,1 GHz con 1 hilo, ~2,9 GHz con 8 ([detalle](06-problemas-conocidos.md#5-cpu-clavado-a-12-ghz-sin-turbo)).
- [x] **Memoria "1 MHz":** intento 3 (ranuras vacías con `Speed = 1600`) confirmado e incluido en la EFI.
- [ ] **WindowServer ~60 %:** volver a medir ahora que el CPU va a velocidad completa, con Safari y Hermes cerrados; si no baja, probar framebuffer de 8 bits y modo HDMI ([detalle](06-problemas-conocidos.md#4-windowserver-alto)).
- [ ] Probar `CpuTSCSync` (Yaming 1.5.3, la de esctech) en lugar de VoodooTSCSync.
- [ ] Comprobar que los estados de reposo C3/C6 del `SSDT-PM` funcionan (consumo y temperatura en reposo).
- [ ] Mapa USB completo (USBToolBox) y revisar audio/Ethernet.
- [ ] Probar los discos SATA II en Sonoma con ALPM desactivado (en Tahoe hizo falta además `CtlnaAHCIPort`).
- [ ] Mover la EFI a la ESP del PM9A1.
- [ ] **Tahoe 26 (25G241)** según miramwh: KDK correspondiente (KdkSupportPkg), sus 6 parches non-monotonic para 25.6.0, y después el parche AVX2.
