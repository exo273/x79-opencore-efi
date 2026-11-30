# 1. Hardware & BIOS

[Español](../es/01-hardware-bios.md) · [Index](../../README.md)

## Hardware

| Component | Model | Notes |
|---|---|---|
| Board | Machinist X79 S7 (C600/X79 chipset) | AMI BIOS 4.6.5, 2024-01-20 |
| CPU | Xeon E5-2650 v2, 8C/16T, Ivy Bridge-EP | **No AVX2, no TSC_ADJUST.** TSC 2600 MHz, FSB 100 MHz |
| RAM | 32 GB DDR3 ECC | |
| GPU | Sapphire Nitro+ RX 580 8 GB (Polaris, `1002:67df`, subsystem `1da2:e366`) | `PciRoot(0x0)/Pci(0x2,0x0)/Pci(0x0,0x0)` |
| NVMe | Samsung PM9A1 256 GB | p1 ESP 2G · p2 Linux 130G · p3 macOS 106.5G |
| LAN | Realtek RTL8111H | |
| USB | 2× EHCI (`00:1a.0`, `00:1d.0`), each behind an internal hub | No native xHCI |
| BIOS chip | Macronix MX25L64xx, 8 MiB | Readable/writable from Linux with `flashrom -p internal -c MX25L6405D` |

## Working BIOS settings

| Option | Value | Why |
|---|---|---|
| **Above 4G Decoding** | **Disabled** | When enabled, macOS hangs at `[ PCI configuration begin ]` |
| **Re-Size BAR** | **Disabled** | Same |
| Launch CSM | Disabled (UEFI only) | |
| VT-d | Disabled | (plus `DisableIoMapper`) |
| Hyper-Threading / Active Cores | Enabled / All | macOS boots on all 16 threads; do **not** limit cores |
| Secure Boot | Disabled | |
| **Aggressive Link Power Management** (SATA) | **Disabled** | I disabled it later, on Tahoe: when enabled, the disks on the SATA II ports timed out ([`tahoe` branch](https://github.com/exo273/x79-opencore-efi/blob/tahoe/docs/en/06-known-issues.md#6-sata-ii-disks-timeouts-and-no-raid)). Not tested on Sonoma |

## What the BIOS does **not** have

The full Setup menu (428 options, hidden ones included) was extracted with UEFIExtract + IFRExtractor:

- **No BCLK** or strap option: only per-core ratios, memory multiplier, QPI and Vcore offset.
- **No TSC option.** The firmware leaves the cores' TSCs ~1,621,224,800 cycles (≈623 ms) apart (measured from Linux); OpenCore has to fix it.
- The DSDT declares **4 sockets** (120 `Processor` objects, SCK0–SCK3) while the MADT only has 16 enabled LAPICs. No flashing needed: OpenCore hands macOS corrected ACPI.

## BIOS backup

```bash
sudo flashrom -p internal -c MX25L6405D -r bios.bin   # read twice, compare sha256
```
Descriptor, ME and BIOS regions are read-write. Do **not** write without an external programmer (CH341A + SOIC-8 clip) at hand.
