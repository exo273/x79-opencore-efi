# X79 OpenCore EFI — Machinist X79 S7 · Xeon E5-2650 v2 · RX 580

**Rama `sonoma` · macOS Sonoma 14.8.9 (23J631, Darwin 23.6.0) instalado y arrancando con los 16 hilos.**
**Branch `sonoma` · macOS Sonoma 14.8.9 (23J631, Darwin 23.6.0) installed and booting on all 16 threads.**

![Acerca de este Mac: Mac Pro 2019 (MacPro7,1), Xeon E5 2,6 GHz, RX 580 8 GB, 32 GB 1600 MHz DDR3, Sonoma 14.8.9](docs/img/sonoma-acerca-de-este-mac.png)

> [!WARNING]
> **ES:** Esta EFI está hecha para *este* equipo. El `PlatformInfo` va vacío: genera tu propio serial/MLB/UUID/ROM (GenSMBIOS, `MacPro7,1`) antes de usarla.
> **EN:** This EFI targets *this* machine. `PlatformInfo` is blanked: generate your own serial/MLB/UUID/ROM (GenSMBIOS, `MacPro7,1`) before using it.

## Estado / Status

| | ES | EN |
|---|---|---|
| ✅ | Arranque con 16 hilos (8C/16T), sin `cpus=1` | Boots on 16 threads (8C/16T), no `cpus=1` |
| ✅ | Instalación de Sonoma en el NVMe PM9A1 (dual boot con Linux) | Sonoma installed on the PM9A1 NVMe (dual boot with Linux) |
| ✅ | USB 2.0 (teclado, mouse, almacenamiento) | USB 2.0 (keyboard, mouse, storage) |
| ✅ | SSH, actualizaciones automáticas desactivadas | SSH, automatic updates disabled |
| ✅ | Aceleración RX 580 por hardware con OCLP (non-AVX2): **Metal 2**, 8 GB VRAM | RX 580 hardware acceleration via OCLP (non-AVX2): **Metal 2**, 8 GB VRAM |
| ✅ | Gestión de energía y turbo del CPU (`SSDT-PM`): 3,1 GHz con 1 hilo | CPU power management and turbo (`SSDT-PM`): 3.1 GHz single-thread |
| ✅ | Memoria a 1600 MHz en "Acerca de este Mac" (12 ranuras) | Memory at 1600 MHz in "About This Mac" (12 slots) |
| ⏳ | Tahoe 26 (ruta de miramwh) | Tahoe 26 (miramwh's route) |

## Documentación / Documentation

| Español | English |
|---|---|
| [1. Hardware y BIOS](docs/es/01-hardware-bios.md) | [1. Hardware & BIOS](docs/en/01-hardware-bios.md) |
| [2. La EFI explicada](docs/es/02-efi.md) | [2. The EFI explained](docs/en/02-efi.md) |
| [3. Instalación y post-instalación](docs/es/03-instalacion.md) | [3. Install & post-install](docs/en/03-install.md) |
| [4. Diagnóstico: de panic a escritorio](docs/es/04-diagnostico.md) | [4. Troubleshooting: from panic to desktop](docs/en/04-troubleshooting.md) |
| [5. Próximos pasos](docs/es/05-proximos-pasos.md) | [5. Next steps](docs/en/05-next-steps.md) |
| [6. Problemas conocidos](docs/es/06-problemas-conocidos.md) | [6. Known issues](docs/en/06-known-issues.md) |

## Lo esencial / The key fixes

1. **TSC desincronizado por la BIOS** (~1.6·10⁹ ciclos entre núcleos) → `UEFI > Quirks > TscSyncTimeout = 500000` + VoodooTSCSync.
   *BIOS leaves TSCs out of sync* → same fix.
2. **Panic `Non-monotonic time` en `thread_unblock`** → parches de kernel non-monotonic de miramwh (Darwin 21–24).
   *`Non-monotonic time` panic* → miramwh's non-monotonic kernel patches.
3. **Cuelgue en `[ PCI configuration begin ]`** → ACPI de esctech (DSDT de stock con IDs de CPU secuenciales, SSDT-UNC) + **Above 4G Decoding y ReBAR desactivados** + `npci=0x3000`.
   *Hang at PCI configuration* → esctech's ACPI + **Above 4G & ReBAR off** + `npci=0x3000`.
4. **Instalar con `-amd_no_dgpu_accel`; después, root patches de OCLP y quitar el flag** → aceleración Metal 2 (CPU sin AVX2).
   *Install with `-amd_no_dgpu_accel`; then OCLP root patches and drop the flag* → Metal 2 acceleration (non-AVX2 CPU).
5. **Sin teclado/mouse** → mapa USB `USBPorts-esc.kext` para los controladores `EH01/EH02`.
   *No keyboard/mouse* → `USBPorts-esc.kext` USB map for `EH01/EH02`.
6. **Sistema lento: no era la GPU, era el CPU clavado a 1,2 GHz** → `SSDT-PM` propio para el E5-2650 v2 (ssdtPRGen, `plugin-type = 0`) y apagar del todo las actualizaciones automáticas.
   *Slow system: not the GPU, the CPU stuck at 1.2 GHz* → our own E5-2650 v2 `SSDT-PM` (ssdtPRGen, `plugin-type = 0`) and fully disabling automatic updates.

## Estructura / Layout

```
EFI/                     OpenCore 1.0.7 (DEBUG) — copiar a la ESP / copy to the ESP
docs/es, docs/en         documentación / documentation
```

## Créditos / Credits

- **miramwh** — parches non-monotonic, IOPCIFamily, ruta a Tahoe y parche Polaris ([MacHackvery](https://github.com/miramwhr-create/MacHackvery)).
- **esctech** — ACPI y mapa USB de la misma placa ([Machinist-X79-S7-Hackintosh](https://github.com/theesctechh/Machinist-X79-S7-Hackintosh)).
- **Acidanthera** (OpenCore, Lilu, VirtualSMC, WhateverGreen, AppleALC, RestrictEvents, CryptexFixup…), **Dortania** (guías, OCLP), **RattletraPM** (VoodooTSCSync), **Piker-Alpha** (ssdtPRGen).

Rama `main` = índice del proyecto. / Branch `main` = project index.
