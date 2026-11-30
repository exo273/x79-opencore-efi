# 1. Hardware y BIOS

[English](../en/01-hardware-bios.md) · [Índice](../../README.md)

## Hardware

| Componente | Modelo | Notas |
|---|---|---|
| Placa | Machinist X79 S7 (chipset C600/X79) | BIOS AMI 4.6.5, 20/01/2024 |
| CPU | Xeon E5-2650 v2, 8C/16T, Ivy Bridge-EP | **Sin AVX2 ni TSC_ADJUST.** TSC 2600 MHz, FSB 100 MHz |
| RAM | 32 GB DDR3 ECC | |
| GPU | Sapphire Nitro+ RX 580 8 GB (Polaris, `1002:67df`, subsistema `1da2:e366`) | `PciRoot(0x0)/Pci(0x2,0x0)/Pci(0x0,0x0)` |
| NVMe | Samsung PM9A1 256 GB | p1 ESP 2G · p2 macOS 236G (antes: p2 Linux 130G · p3 macOS 106.5G) |
| HDD | Toshiba MQ01ABD100, 2× WD10PURZ, WD10JPVX (1 TB) | Controlador SATA X79/C602 `8086:1d02`; enlace a 3 Gbit/s |
| Red | Realtek RTL8111H | |
| USB | 2× EHCI (`00:1a.0`, `00:1d.0`), cada uno con hub interno | Sin xHCI nativo |
| Chip BIOS | Macronix MX25L64xx, 8 MiB | Legible y escribible desde Linux con `flashrom -p internal -c MX25L6405D` |

## Ajustes de BIOS que funcionan

| Opción | Valor | Por qué |
|---|---|---|
| **Above 4G Decoding** | **Disabled** | Con Enabled, macOS se me colgaba en `[ PCI configuration begin ]` |
| **Re-Size BAR** | **Disabled** | Ídem |
| Launch CSM | Disabled (solo UEFI) | |
| VT-d | Disabled | (además `DisableIoMapper`) |
| Hyper-Threading / Active Cores | Enabled / All | macOS arranca con los 16 hilos; **no** limites núcleos |
| Secure Boot | Disabled | |
| SATA Mode | AHCI | |
| **Aggressive Link Power Management** (SATA) | **Disabled** | Activado, los discos de los puertos SATA II daban timeouts en Tahoe ([ver](06-problemas-conocidos.md#6-discos-sata-ii-timeouts-y-raid-imposible)) |

## Lo que la BIOS **no** tiene

Extraje el menú completo (428 opciones, incluidas las ocultas) con UEFIExtract + IFRExtractor, y esto es lo que no está:

- **No hay opción de BCLK** ni de *strap*: solo multiplicadores por núcleo, multiplicador de RAM, QPI y offset de Vcore.
- **No hay opción de TSC.** El desfase del TSC entre núcleos (~1 621 224 800 ciclos ≈ 623 ms, medido desde Linux) lo deja el firmware y hay que corregirlo en OpenCore.
- El DSDT declara **4 sockets** (120 objetos `Processor`, SCK0–SCK3) aunque la MADT solo tiene 16 LAPIC habilitados. No hace falta flashear nada: OpenCore entrega la ACPI corregida.

## Respaldo de la BIOS

```bash
sudo flashrom -p internal -c MX25L6405D -r bios.bin   # leer dos veces y comparar sha256
```

Las regiones descriptor, ME y BIOS están en lectura/escritura. **No** escribas sin un programador externo (CH341A + pinza SOIC-8) a mano.
