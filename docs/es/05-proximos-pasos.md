# 5. Próximos pasos

[English](../en/05-next-steps.md) · [Índice](../../README.md)

## Tahoe 26.7.3 (25G342)

- [x] Comprobar los 6 parches non-monotonic de miramwh contra el kernel de 25G342 (1 coincidencia cada uno, igual que en 25G241).
- [x] EFI de Tahoe: config de Sonoma + parches y bloqueos de miramwh, limitados a Darwin 25.
- [x] `nonmonotomic.sh` adaptado a 25G342 y sin duplicados ([`docs/scripts/nonmonotomic-tahoe.sh`](../scripts/nonmonotomic-tahoe.sh)).
- [ ] Respaldo del Sonoma que funciona.
- [ ] Arrancar Sonoma con la EFI de Tahoe (comprobación previa).
- [ ] Actualizar a 26.7.3 con `startosinstall`.
- [ ] Primer arranque de Tahoe con los 16 hilos y los parches non-monotonic ya incluidos en la EFI; si falla por `Non-monotonic time`, un núcleo en BIOS solo como contingencia.
- [ ] Instalar KDK 25G342 y ejecutar el parche Polaris `26V2` (primero `--check`).
- [ ] Quitar `-amd_no_dgpu_accel` y desactivar los `Kernel > Block` de AMD; comprobar 16 hilos y Metal.
- [ ] Medir la frecuencia del CPU (`SSDT-PM`) en Tahoe.
- [ ] Publicar el resultado y avisar a miramwh (su tabla de MacHackvery marca la Tahoe de EXO273 como ⚠️ WORKING).

## Pendiente de Sonoma que sigue valiendo

- [ ] Probar `CpuTSCSync` en lugar de VoodooTSCSync.
- [ ] Comprobar los estados de reposo C3/C6 del `SSDT-PM`.
- [ ] Mapa USB completo y revisar audio/Ethernet.
- [ ] Mover la EFI a la ESP del PM9A1.
