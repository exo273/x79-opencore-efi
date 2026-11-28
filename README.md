# X79 OpenCore EFI — Machinist X79 S7 · Xeon E5-2650 v2 · RX 580

**Rama `tahoe` · macOS Tahoe 26.7.3 (25G342, Darwin 25.6.0) — ⚠️ en preparación: EFI lista, actualización sin probar todavía.**
**Branch `tahoe` · macOS Tahoe 26.7.3 (25G342, Darwin 25.6.0) — ⚠️ in progress: EFI ready, upgrade not tested yet.**

> [!WARNING]
> **ES:** Esta EFI está hecha para *este* equipo. El `PlatformInfo` va vacío: genera tu propio serial/MLB/UUID/ROM (GenSMBIOS, `MacPro7,1`). La `config.plist` es la de **instalación** (`-amd_no_dgpu_accel` y `Kernel > Block` de AMD activos); después del parche Polaris hay que quitarlos ([cap. 3](docs/es/03-instalacion.md#5-quitar-la-configuración-de-instalación)).
> **EN:** This EFI targets *this* machine. `PlatformInfo` is blanked: generate your own serial/MLB/UUID/ROM (GenSMBIOS, `MacPro7,1`). `config.plist` is the **install** config (`-amd_no_dgpu_accel` and the AMD `Kernel > Block` entries on); remove them after the Polaris patch ([ch. 3](docs/en/03-install.md#5-drop-the-install-settings)).

## Ruta / Route

```
Sonoma 14.8.9 (rama sonoma)  ──►  actualizar con todos los núcleos a 26.7.3 (25G342)  ──►  KDK + parche Polaris 26V2  ──►  quitar flag, Metal
Sonoma 14.8.9 (sonoma branch) ──►  upgrade with all cores to 26.7.3 (25G342)           ──►  KDK + Polaris patch 26V2 ──►  drop flag, Metal
```

## Estado / Status

| | ES | EN |
|---|---|---|
| ✅ | 6 parches non-monotonic de miramwh comprobados contra el kernel de 25G342 (1 coincidencia cada uno) | miramwh's 6 non-monotonic patches checked against the 25G342 kernel (1 match each) |
| ✅ | EFI = la de Sonoma que funciona + lo de Tahoe, limitado a Darwin 25 | EFI = the working Sonoma one + Tahoe additions, limited to Darwin 25 |
| ✅ | USB EHCI: `AppleUSBEHCI` sigue en Tahoe 26.7.3 | EHCI USB: `AppleUSBEHCI` still ships in Tahoe 26.7.3 |
| ⏳ | Actualización a 26.7.3 | Upgrade to 26.7.3 |
| ⏳ | Parche Polaris (Metal) | Polaris patch (Metal) |

## Documentación / Documentation

| Español | English |
|---|---|
| [1. Hardware y BIOS](docs/es/01-hardware-bios.md) | [1. Hardware & BIOS](docs/en/01-hardware-bios.md) |
| [2. La EFI explicada](docs/es/02-efi.md) | [2. The EFI explained](docs/en/02-efi.md) |
| [3. De Sonoma a Tahoe 26.7.3](docs/es/03-instalacion.md) | [3. From Sonoma to Tahoe 26.7.3](docs/en/03-install.md) |
| [4. Diagnóstico: de panic a escritorio](docs/es/04-diagnostico.md) | [4. Troubleshooting: from panic to desktop](docs/en/04-troubleshooting.md) |
| [5. Próximos pasos](docs/es/05-proximos-pasos.md) | [5. Next steps](docs/en/05-next-steps.md) |
| [6. Problemas conocidos](docs/es/06-problemas-conocidos.md) | [6. Known issues](docs/en/06-known-issues.md) |

Script: [`docs/scripts/nonmonotomic-tahoe.sh`](docs/scripts/nonmonotomic-tahoe.sh) — el `nonmonotomic.sh` de miramwh adaptado a 25G342, sin duplicar parches (esta EFI ya los trae). / miramwh's `nonmonotomic.sh` adapted to 25G342, without duplicating patches (this EFI already has them).

## Estructura / Layout

```
EFI/                     OpenCore 1.0.7 (DEBUG) — copiar al USB / copy to the USB
docs/es, docs/en         documentación / documentation
docs/scripts             nonmonotomic-tahoe.sh
```

## Créditos / Credits

- **miramwh** — ruta a Tahoe, parches non-monotonic (Darwin 21–24 y Tahoe 25.6.0), IOPCIFamily, parches OCLP de Tahoe, bloqueo de la pila AMD en el primer arranque sin aceleración y el parche Polaris `manual.amd.polaris.patch.26V2.py`: [**MacHackvery**](https://github.com/miramwhr-create/MacHackvery) ([guía de Tahoe](https://github.com/miramwhr-create/MacHackvery/blob/main/docsmiramwh26), [scripts](https://github.com/miramwhr-create/MacHackvery/releases/tag/EVERYONE)).
  *Tahoe route, non-monotonic patches (Darwin 21–24 and Tahoe 25.6.0), IOPCIFamily, Tahoe OCLP patches, AMD-stack block on the first unaccelerated boot and the Polaris patch.*
- **esctech** — ACPI y mapa USB de la misma placa / ACPI & USB map for the same board ([Machinist-X79-S7-Hackintosh](https://github.com/theesctechh/Machinist-X79-S7-Hackintosh)).
- **Acidanthera** (OpenCore, Lilu, VirtualSMC, WhateverGreen, AppleALC, RestrictEvents, CryptexFixup…), **Dortania** (guías, OCLP, [KdkSupportPkg](https://github.com/dortania/KdkSupportPkg), [PatcherSupportPkg](https://github.com/dortania/PatcherSupportPkg)), **RattletraPM** (VoodooTSCSync), **Piker-Alpha** (ssdtPRGen).

> MacHackvery y la EFI de esctech no declaran licencia: aquí se enlazan y se citan. El script del parche Polaris no se redistribuye; `nonmonotomic-tahoe.sh` es una adaptación con crédito. / MacHackvery and esctech's EFI declare no license: they are linked and credited here. The Polaris patch script is not redistributed; `nonmonotomic-tahoe.sh` is a credited adaptation.

Rama `main` = índice del proyecto. / Branch `main` = project index.
