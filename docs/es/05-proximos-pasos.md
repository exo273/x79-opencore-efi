# 5. Próximos pasos

[English](../en/05-next-steps.md) · [Índice](../../README.md)

## Tahoe 26.7.3 (25G342)

- [x] Comprobar los 6 parches non-monotonic de miramwh contra el kernel de 25G342 (1 coincidencia cada uno, igual que en 25G241).
- [x] EFI de Tahoe: config de Sonoma + parches y bloqueos de miramwh, limitados a Darwin 25.
- [x] `nonmonotomic.sh` adaptado a 25G342 y sin duplicados ([`docs/scripts/nonmonotomic-tahoe.sh`](../scripts/nonmonotomic-tahoe.sh)).
- [x] Respaldo de la EFI de Sonoma en Ventoy; **sin respaldo completo del sistema** por decisión del usuario.
- [x] Arrancar Sonoma con la EFI de Tahoe (comprobación previa, sin aceleración).
- [x] Actualizar a 26.7.3 desde Ajustes > Actualización de software (no se usó `startosinstall`).
- [x] Primer arranque de Tahoe con los 16 hilos y los seis parches non-monotonic ya incluidos; OpenCore registró `Success` para cada uno.
- [x] Instalar KDK 25G342 y ejecutar por SSH el parche Polaris `26V2` (primero `--check`).
- [x] Quitar `-amd_no_dgpu_accel` desde CachyOS; **sin desactivar** las 11 entradas `Kernel > Block` de AMD (OpenCore: `Not Found`). Comprobados 16 hilos, RX 580 8 GB, Metal 2.
- [x] Medir la frecuencia del CPU (`SSDT-PM`) en Tahoe: ~3,21 GHz con 1 hilo, ~2,76 GHz con 8.
- [ ] Arrancar la variante USB OpenCore 1.0.8 RELEASE con selector GoldenGate y sin `-v`; [procedimiento y reversión](07-postinstalacion.md). EFI publicada en GitHub aún 1.0.7 DEBUG.
- [ ] Comprobar estabilidad en uso prolongado; informar el resultado a miramwh.

## Pendiente de Sonoma que sigue valiendo

- [ ] Probar `CpuTSCSync` en lugar de VoodooTSCSync.
- [ ] Comprobar los estados de reposo C3/C6 del `SSDT-PM`.
- [ ] Mapa USB completo y revisar audio/Ethernet.
- [ ] Mover la EFI a la ESP del PM9A1.
