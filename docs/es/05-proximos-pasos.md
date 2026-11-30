# 5. Próximos pasos

[English](../en/05-next-steps.md) · [Índice](../../README.md)

## Tahoe 26.7.3 (25G342)

- [x] Comprobé los 6 parches non-monotonic de miramwh contra el kernel de 25G342 (1 coincidencia cada uno, igual que en 25G241).
- [x] EFI de Tahoe: config de Sonoma + parches y bloqueos de miramwh, limitados a Darwin 25.
- [x] `nonmonotomic.sh` adaptado a 25G342 y sin duplicados ([`docs/scripts/nonmonotomic-tahoe.sh`](../scripts/nonmonotomic-tahoe.sh)).
- [x] Respaldé la EFI de Sonoma en el USB Ventoy; no hice respaldo completo del sistema.
- [x] Arranqué Sonoma con la EFI de Tahoe (comprobación previa, sin aceleración).
- [x] Actualicé a 26.7.3 desde Ajustes > Actualización de software (no usé `startosinstall`).
- [x] Primer arranque de Tahoe con los 16 hilos y los seis parches non-monotonic ya incluidos; OpenCore registró `Success` para cada uno.
- [x] Instalé KDK 25G342 y ejecuté por SSH el parche Polaris `26V2` (primero `--check`).
- [x] Quité `-amd_no_dgpu_accel` desde CachyOS; **no desactivé** las 11 entradas `Kernel > Block` de AMD (OpenCore: `Not Found`). Comprobados 16 hilos, RX 580 8 GB, Metal 2.
- [x] Medí la frecuencia del CPU (`SSDT-PM`) en Tahoe: ~3,21 GHz con 1 hilo, ~2,76 GHz con 8.
- [x] Arranqué Tahoe desde el USB con la variante OpenCore 1.0.8 RELEASE y los boot-args sin `-v`.
- [x] GoldenGate con iconos tras añadir `Font_1x.png` y `Font_2x.png`; Tahoe arrancó sin USB desde la ESP del PM9A1 con OpenCore 1.0.8 RELEASE ([detalles](07-postinstalacion.md)).
- [x] Publiqué la EFI 1.0.8 RELEASE anonimizada en la rama `tahoe`.
- [x] Moví el APFS al hueco de CachyOS y lo amplié a todo el PM9A1 sin reinstalar ([detalles](07-postinstalacion.md#tahoe-en-todo-el-pm9a1-sin-cachyos)).
- [x] OpenCore arranca directo desde `BOOTX64.EFI`, sin systemd-boot; `LauncherOption = Full`; la ESP oculta con `.contentVisibility`.
- [x] `en0` integrada (`built-in`) e iCloud con sesión iniciada; sin emulación T2.
- [ ] Probar iMessage y FaceTime con un mensaje y una llamada reales.
- [x] SATA II en Tahoe: `CtlnaAHCIPort` para `1d02` + ALPM desactivado; arranca sin USB ([detalles](06-problemas-conocidos.md#6-discos-sata-ii-timeouts-y-raid-imposible)).
- [x] RAIDZ1 de OpenZFS con 3 HDD (`ONLINE`), sin el WD10JPVX.
- [ ] RAIDZ1: escritura/lectura larga, `zpool scrub` y comprobación tras reiniciar.
- [ ] Averiguar si el fallo de `PRT4` es el WD10JPVX, el cable o el puerto.
- [ ] Comprobar estabilidad en uso prolongado; contarle el resultado a miramwh.

## Pendiente de Sonoma que sigue valiendo

- [ ] Probar `CpuTSCSync` en lugar de VoodooTSCSync.
- [ ] Comprobar los estados de reposo C3/C6 del `SSDT-PM`.
- [ ] Mapa USB completo y revisar audio/Ethernet.
