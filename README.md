# X79 OpenCore EFI — Machinist X79 S7 · Xeon E5-2650 v2 · RX 580

**ES** · macOS moderno en una placa china X79 con un Xeon Ivy Bridge-EP sin AVX2.
**EN** · Modern macOS on a Chinese X79 board with a non-AVX2 Ivy Bridge-EP Xeon.

Esta rama solo es un índice: **cada versión de macOS tiene su propia rama** con la EFI y su documentación.
This branch is just an index: **each macOS version has its own branch** with the EFI and its documentation.

## Ramas / Branches

| Rama / Branch | macOS | Estado / Status |
|---|---|---|
| [**`sonoma`**](https://github.com/exo273/x79-opencore-efi/tree/sonoma) | 14.8.9 (Darwin 23) | ✅ Instalado, 16 hilos, USB, SSH, aceleración Metal 2 (OCLP), turbo del CPU (SSDT-PM) / Installed, 16 threads, USB, SSH, Metal 2 acceleration (OCLP), CPU turbo (SSDT-PM) |
| [**`tahoe`**](https://github.com/exo273/x79-opencore-efi/tree/tahoe) | 26.7.3 (25G342, Darwin 25) | ✅ Instalado y arrancado: 16 hilos, Metal 2, SSDT-PM; SATA II con `CtlnaAHCIPort` + ALPM desactivado, RAIDZ1 de OpenZFS; NVMe entero para macOS, OpenCore directo, iCloud / Installed and booted: 16 threads, Metal 2, SSDT-PM; SATA II via `CtlnaAHCIPort` + ALPM disabled, OpenZFS RAIDZ1; whole NVMe for macOS, direct OpenCore boot, iCloud |

## Hardware

| | |
|---|---|
| Placa / Board | Machinist X79 S7 (C600/X79), BIOS AMI 4.6.5 |
| CPU | Xeon E5-2650 v2 — 8C/16T, Ivy Bridge-EP, sin AVX2 ni TSC_ADJUST / no AVX2, no TSC_ADJUST |
| RAM | 32 GB DDR3 ECC |
| GPU | Sapphire Nitro+ RX 580 8 GB (Polaris) |
| Disco / Disk | Samsung PM9A1 NVMe (solo macOS / macOS only) |
| HDD | 4× 1 TB SATA (Toshiba MQ01ABD100, 2× WD10PURZ, WD10JPVX) |

## ¿Por qué es difícil? / Why is it hard?

**ES**
- La BIOS deja el **TSC desincronizado** entre núcleos (~623 ms) y la CPU no tiene `TSC_ADJUST` para corregirlo. Desde Monterey, macOS hace panic por eso (`AppleACPICPU`, luego `Non-monotonic time`).
- El DSDT declara **4 sockets** (120 procesadores) para una CPU de 16 hilos, y la enumeración PCI se cuelga en X79 si no se ajusta la ACPI y se desactiva *Above 4G Decoding*.
- Sin AVX2, desde Ventura hacen falta parches extra (Rosetta, gráficos Polaris) y, para Tahoe, parches de kernel específicos de cada build.

**EN**
- The BIOS leaves the **TSC out of sync** across cores (~623 ms) and the CPU has no `TSC_ADJUST` to fix it. Since Monterey, macOS panics on it (`AppleACPICPU`, then `Non-monotonic time`).
- The DSDT declares **4 sockets** (120 processors) for a 16-thread CPU, and PCI enumeration hangs on X79 unless ACPI is fixed and *Above 4G Decoding* is disabled.
- Without AVX2, Ventura+ needs extra patches (Rosetta, Polaris graphics), and Tahoe needs build-specific kernel patches.

El detalle de cada arreglo está en la documentación de cada rama. / Each branch documents every fix in detail.

## Ruta / Route

```
Sonoma 14  ──►  Tahoe 26.7.3 (25G342)  ──►  parche Polaris / Polaris patch (Metal)
```

## Créditos / Credits

- **miramwh** — parches non-monotonic e IOPCIFamily, ruta a Tahoe, parche Polaris / non-monotonic & IOPCIFamily patches, Tahoe route, Polaris patch ([MacHackvery](https://github.com/miramwhr-create/MacHackvery))
- **esctech** — ACPI y mapa USB de la misma placa / ACPI & USB map for the same board ([Machinist-X79-S7-Hackintosh](https://github.com/theesctechh/Machinist-X79-S7-Hackintosh))
- **Acidanthera**, **Dortania**, **RattletraPM**, **Piker-Alpha** — OpenCore, kexts, guías, KDK, ssdtPRGen / OpenCore, kexts, guides, KDKs, ssdtPRGen

> [!WARNING]
> Las EFI son para *este* equipo y van sin SMBIOS: genera tu propio serial/MLB/UUID/ROM.
> The EFIs target *this* machine and ship without SMBIOS: generate your own serial/MLB/UUID/ROM.
