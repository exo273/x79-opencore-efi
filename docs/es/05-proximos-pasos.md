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
- [ ] Selector OpenCanopy: vi el menú de texto numerado en lugar de GoldenGate. Añadí al USB `Font_1x.png` y `Font_2x.png`, que faltaban; aún no comprobé si aparece el tema. [Detalles](07-postinstalacion.md).
- [ ] Publicar la EFI 1.0.8 anonimizada en la rama `tahoe` cuando el selector esté resuelto; lo publicado en GitHub sigue siendo 1.0.7 DEBUG.
- [ ] Comprobar estabilidad en uso prolongado; contarle el resultado a miramwh.

## Pendiente de Sonoma que sigue valiendo

- [ ] Probar `CpuTSCSync` en lugar de VoodooTSCSync.
- [ ] Comprobar los estados de reposo C3/C6 del `SSDT-PM`.
- [ ] Mapa USB completo y revisar audio/Ethernet.
- [ ] Mover la EFI a la ESP del PM9A1.
