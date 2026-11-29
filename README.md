# X79 OpenCore EFI — Machinist X79 S7 · Xeon E5-2650 v2 · RX 580

**Rama `tahoe` · macOS Tahoe 26.7.3 (25G342, Darwin 25.6.0) — ✅ instalado y arrancado con 16 hilos, Metal 2 y turbo de CPU.**
**Branch `tahoe` · macOS Tahoe 26.7.3 (25G342, Darwin 25.6.0) — ✅ installed and booted with 16 threads, Metal 2 and CPU turbo.**

![Tahoe 26.7.3 on my X79: About This Mac, RX 580 and 32 GB DDR3. Serial number and IP obscured.](docs/img/tahoe-26.7.3-acerca-de-este-mac.png)

Captura de mi escritorio en Tahoe 26.7.3, con el número de serie y la IP tapados. / My Tahoe 26.7.3 desktop, with the serial number and IP address obscured.

> [!WARNING]
> **ES:** Esta EFI está hecha para *este* equipo. El `PlatformInfo` va vacío: genera tu propio serial/MLB/UUID/ROM (GenSMBIOS, `MacPro7,1`). La `config.plist` que publico es con la que **arranqué Tahoe ya con aceleración**: no lleva `-amd_no_dgpu_accel`, pero mantengo las 11 entradas `Kernel > Block` de AMD activadas porque OpenCore informó `Not Found` y la RX 580 cargó igual. Para la actualización inicial agrega el flag un rato; está en el [cap. 3](docs/es/03-instalacion.md#3-actualizar).
> **EN:** This EFI targets *this* machine. `PlatformInfo` is blanked: generate your own serial/MLB/UUID/ROM (GenSMBIOS, `MacPro7,1`). The published `config.plist` is the one **I booted accelerated Tahoe with**: it has no `-amd_no_dgpu_accel`, but keeps the 11 enabled AMD `Kernel > Block` entries because OpenCore reported `Not Found` and the RX 580 loaded anyway. Add the flag temporarily for the initial upgrade; see [ch. 3](docs/en/03-install.md#3-upgrade).

> **ES:** El `EFI/` de este repo sigue en **OpenCore 1.0.7 DEBUG**, que es lo publicado. La variante **1.0.8 RELEASE** con la que arranco ahora vive solo en el USB (`/Volumes/OPENCORE/EFI`) y arranca Tahoe con los boot-args sin `-v`; el tema OpenCanopy GoldenGate no se ve todavía, así que **no doy el selector por validado** ([cap. 7](docs/es/07-postinstalacion.md)).
> **EN:** This repo's `EFI/` is still **OpenCore 1.0.7 DEBUG**, which is what is published. The **1.0.8 RELEASE** variant I boot now lives only on the USB (`/Volumes/OPENCORE/EFI`) and boots Tahoe with boot-args without `-v`; the OpenCanopy GoldenGate theme does not show yet, so **I don't consider the picker validated** ([ch. 7](docs/en/07-post-install.md)).

## Ruta / Route

```
Sonoma 14.8.9 (rama sonoma)  ──►  actualizar con todos los núcleos a 26.7.3 (25G342)  ──►  KDK + parche Polaris 26V2  ──►  quitar flag, Metal
Sonoma 14.8.9 (sonoma branch) ──►  upgrade with all cores to 26.7.3 (25G342)           ──►  KDK + Polaris patch 26V2 ──►  drop flag, Metal
```

## Estado / Status

| | ES | EN |
|---|---|---|
| ✅ | Comprobé los 6 parches non-monotonic de miramwh contra el kernel de 25G342 (1 coincidencia cada uno) | I checked miramwh's 6 non-monotonic patches against the 25G342 kernel (1 match each) |
| ✅ | EFI = la de Sonoma que funciona + lo de Tahoe, limitado a Darwin 25 | EFI = the working Sonoma one + Tahoe additions, limited to Darwin 25 |
| ✅ | USB EHCI: `AppleUSBEHCI` sigue en Tahoe 26.7.3 | EHCI USB: `AppleUSBEHCI` still ships in Tahoe 26.7.3 |
| ✅ | Actualicé a Tahoe 26.7.3 (25G342) desde Ajustes con 16 hilos | I upgraded to Tahoe 26.7.3 (25G342) from Software Update with 16 threads |
| ✅ | Polaris 26V2: RX 580 8 GB, **Metal 2** (no comprobé Metal 3) | Polaris 26V2: RX 580 8 GB, **Metal 2** (Metal 3 not observed) |
| ✅ | SSDT-PM: ~3,21 GHz con 1 hilo, ~2,76 GHz con 8 | SSDT-PM: ~3.21 GHz single-thread, ~2.76 GHz on 8 threads |
| ✅ | Tahoe arranca desde el USB con OpenCore 1.0.8 RELEASE y boot-args sin `-v` | Tahoe boots from the USB with OpenCore 1.0.8 RELEASE and boot-args without `-v` |
| ⏳ | Selector: apareció el menú de texto numerado; añadí las imágenes de fuente `.png` que faltaban y queda probar el arranque | Picker: the numbered text menu appeared; I added the missing font `.png` images and have yet to test another boot |

## Documentación / Documentation

| Español | English |
|---|---|
| [1. Hardware y BIOS](docs/es/01-hardware-bios.md) | [1. Hardware & BIOS](docs/en/01-hardware-bios.md) |
| [2. La EFI explicada](docs/es/02-efi.md) | [2. The EFI explained](docs/en/02-efi.md) |
| [3. De Sonoma a Tahoe 26.7.3](docs/es/03-instalacion.md) | [3. From Sonoma to Tahoe 26.7.3](docs/en/03-install.md) |
| [4. Diagnóstico: de panic a escritorio](docs/es/04-diagnostico.md) | [4. Troubleshooting: from panic to desktop](docs/en/04-troubleshooting.md) |
| [5. Próximos pasos](docs/es/05-proximos-pasos.md) | [5. Next steps](docs/en/05-next-steps.md) |
| [6. Problemas conocidos](docs/es/06-problemas-conocidos.md) | [6. Known issues](docs/en/06-known-issues.md) |
| [7. Postinstalación: OpenCore 1.0.8 RELEASE](docs/es/07-postinstalacion.md) | [7. Post-install: OpenCore 1.0.8 RELEASE](docs/en/07-post-install.md) |

Script: [`docs/scripts/nonmonotomic-tahoe.sh`](docs/scripts/nonmonotomic-tahoe.sh) — el `nonmonotomic.sh` de miramwh adaptado a 25G342, sin duplicar parches (esta EFI ya los trae). / miramwh's `nonmonotomic.sh` adapted to 25G342, without duplicating patches (this EFI already has them).

## Estructura / Layout

```
EFI/                     OpenCore 1.0.7 (DEBUG) — copiar al USB / copy to the USB
docs/es, docs/en         documentación / documentation
docs/scripts             nonmonotomic-tahoe.sh
```

La 1.0.8 RELEASE no está en el repo: la tengo en el USB, en `/Volumes/OPENCORE/EFI`, con su respaldo completo en `/Volumes/OPENCORE/respaldos/`. / 1.0.8 RELEASE is not in the repo: I keep it on the USB at `/Volumes/OPENCORE/EFI`, with a full backup under `/Volumes/OPENCORE/respaldos/`.

## Créditos / Credits

- **miramwh** — ruta a Tahoe, parches non-monotonic (Darwin 21–24 y Tahoe 25.6.0), IOPCIFamily, parches OCLP de Tahoe, entradas `Kernel > Block` de AMD usadas durante la preparación y el parche Polaris `manual.amd.polaris.patch.26V2.py`: [**MacHackvery**](https://github.com/miramwhr-create/MacHackvery) ([guía de Tahoe](https://github.com/miramwhr-create/MacHackvery/blob/main/docsmiramwh26), [scripts](https://github.com/miramwhr-create/MacHackvery/releases/tag/EVERYONE)).
  *Tahoe route, non-monotonic patches (Darwin 21–24 and Tahoe 25.6.0), IOPCIFamily, Tahoe OCLP patches, AMD `Kernel > Block` entries used during preparation and the Polaris patch.*
- **esctech** — ACPI y mapa USB de la misma placa / ACPI & USB map for the same board ([Machinist-X79-S7-Hackintosh](https://github.com/theesctechh/Machinist-X79-S7-Hackintosh)).
- **Acidanthera** (OpenCore, Lilu, VirtualSMC, WhateverGreen, AppleALC, RestrictEvents, CryptexFixup…), **Dortania** (guías, OCLP, [KdkSupportPkg](https://github.com/dortania/KdkSupportPkg), [PatcherSupportPkg](https://github.com/dortania/PatcherSupportPkg)), **RattletraPM** (VoodooTSCSync), **Piker-Alpha** (ssdtPRGen).

> MacHackvery y la EFI de esctech no declaran licencia: aquí los enlazo y los cito. El script del parche Polaris no se redistribuye; `nonmonotomic-tahoe.sh` es una adaptación con crédito. / MacHackvery and esctech's EFI declare no license: I link and credit them here. The Polaris patch script is not redistributed; `nonmonotomic-tahoe.sh` is a credited adaptation.

Rama `main` = índice del proyecto. / Branch `main` = project index.
