# 1. Hardware y BIOS

[English](../en/01-hardware-bios.md) · [Índice](../../README.md)

## Hardware

| Componente | Modelo | Notas |
|---|---|---|
| Placa | Machinist X79 S7 (chipset C600/X79) | BIOS AMI 4.6.5, 20/01/2024 |
| CPU | Xeon E5-2650 v2, 8C/16T, Ivy Bridge-EP | **Sin AVX2 ni TSC_ADJUST.** TSC 2600 MHz, FSB 100 MHz |
| RAM | 32 GB DDR3 ECC | |
| GPU | Sapphire Nitro+ RX 580 8 GB (Polaris, `1002:67df`, subsistema `1da2:e366`) | `PciRoot(0x0)/Pci(0x2,0x0)/Pci(0x0,0x0)` |
| NVMe | Samsung PM9A1 256 GB | p1 ESP 2G · p2 Linux 130G · p3 macOS 106.5G |
| Red | Realtek RTL8111H | |
| USB | 2× EHCI (`00:1a.0`, `00:1d.0`), cada uno con hub interno | Sin xHCI nativo |
| Chip BIOS | Macronix MX25L64xx, 8 MiB | Legible/escribible desde Linux con `flashrom -p internal -c MX25L6405D` |

## Ajustes de BIOS que funcionan

| Opción | Valor | Por qué |
|---|---|---|
| **Above 4G Decoding** | **Disabled** | Con Enabled, macOS se cuelga en `[ PCI configuration begin ]` |
| **Re-Size BAR** | **Disabled** | Ídem |
| Launch CSM | Disabled (solo UEFI) | |
| VT-d | Disabled | (además `DisableIoMapper`) |
| Hyper-Threading / Active Cores | Enabled / All | macOS arranca con los 16 hilos; **no** limitar núcleos |
| Secure Boot | Disabled | |
| **Aggressive Link Power Management** (SATA) | **Disabled** | Lo desactivé más tarde, en Tahoe: activado, los discos de los puertos SATA II daban timeouts ([rama `tahoe`](https://github.com/exo273/x79-opencore-efi/blob/tahoe/docs/es/06-problemas-conocidos.md#6-discos-sata-ii-timeouts-y-raid-imposible)). En Sonoma no lo probé |

## Lo que la BIOS **no** tiene

Se extrajo el menú completo (428 opciones, incluidas las ocultas) con UEFIExtract + IFRExtractor:

- **No hay opción de BCLK** ni de *strap*: solo multiplicadores por núcleo, multiplicador de RAM, QPI y offset de Vcore.
- **No hay opción de TSC.** El desfase del TSC entre núcleos (~1 621 224 800 ciclos ≈ 623 ms, medido desde Linux) lo deja el firmware y hay que corregirlo en OpenCore.
- Declara **4 sockets** en el DSDT (120 objetos `Processor`, SCK0–SCK3) aunque la MADT solo tiene 16 LAPIC habilitados. No hace falta flashear nada: OpenCore entrega la ACPI corregida.

## Respaldo de la BIOS

```bash
sudo flashrom -p internal -c MX25L6405D -r bios.bin   # leer dos veces y comparar sha256
```
Las regiones descriptor, ME y BIOS están en lectura/escritura. **No** escribas sin un programador externo (CH341A + pinza SOIC-8) a mano.
