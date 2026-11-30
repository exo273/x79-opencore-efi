# 2. La EFI explicada

[English](../en/02-efi.md) · [Índice](../../README.md)

OpenCore **1.0.8 RELEASE**. En el PM9A1 comprobé el arranque de Tahoe 26.7.3 sin USB, con GoldenGate, 16 hilos y RX 580 Metal 2. Validé la config con `ocvalidate` 1.0.8 sin avisos; serial, MLB, UUID y ROM van anonimizados en GitHub. La ESP interna es ahora esta misma EFI, con mi SMBIOS ([postinstalación](07-postinstalacion.md)).

## SMBIOS

`MacPro7,1`, `UpdateSMBIOSMode = Create`. **Serial, MLB, UUID y ROM van vacíos en el repo**: genera los tuyos con GenSMBIOS. Para iCloud/iMessage la `ROM` debe ser la MAC de `en0`.

## DeviceProperties

| Ruta | Propiedad | Por qué |
|---|---|---|
| `PciRoot(0x0)/Pci(0x1b,0x0)` | `layout-id = 0b000000` | Audio (AppleALC, layout 11) |
| `PciRoot(0x0)/Pci(0x1C,0x4)/Pci(0x0,0x0)` | `built-in = 01` | Realtek RTL8111H como interfaz integrada; sin esto `en0` sale con `IOBuiltin = No` y iServices puede fallar ([ver](07-postinstalacion.md#icloud-e-iservices)) |

## ACPI (de esctech, misma placa)

| Tabla | Qué hace |
|---|---|
| `esc-DSDT.aml` | DSDT de **stock de esta placa** con dos cambios: IDs de procesador secuenciales (`C010`=0x10, …; el original salta a 0x80) y ventana **MMIOH en cero** |
| `esc-SSDT-UNC.aml` | Desactiva los dispositivos *uncore* que rompen `IOPCIFamily`/`AppleACPIPlatform` desde Big Sur en X79 |
| `esc-SSDT-EC.aml` | EC falso |
| `esc-SSDT-HDEF.aml`, `esc-SSDT-IMEI.aml` | Audio e IMEI |
| `SSDT-PM-2650v2.aml` | **Mía, no de esctech.** Gestión de energía para el E5-2650 v2 (ssdtPRGen, `plugin-type = 0`): sin ella el CPU se me quedaba a 1,2 GHz. Con otro CPU hay que regenerarla ([ver](06-problemas-conocidos.md#5-cpu-clavado-a-12-ghz-sin-turbo)) |

Quité `esc-SSDT-PLUG.aml` (`plugin-type = 1`): no corresponde a Ivy Bridge.

Parches ACPI: HPET `_CRS`→`XCRS`, IRQ de TMR/PIC/RTC (los clásicos de Dortania), y renombres USB `EUSB/USBE/EHC1/EHC2` → `EH01/EH02`.

> Lo probé y lo descarté: DSDT recortado a 1 socket + `SSDT-CpuPm-1S` (propios). Arranca el kernel pero se cuelga en la configuración PCI. Ver [diagnóstico](04-diagnostico.md).

## Kexts

| Kext | Versión | Para qué |
|---|---|---|
| Lilu | 1.7.2 | Motor de parches (base de los demás) |
| VirtualSMC + SMCProcessor + SMCSuperIO | 1.3.8 | Emulación SMC, sensores |
| WhateverGreen | 1.7.1 | GPU (solo hasta Darwin 24) |
| AppleALC | 1.9.8 | Audio, `alcid=11` |
| RealtekRTL8111 | 3.0.0 | Ethernet RTL8111H |
| NVMeFix | 1.1.3 | Energía del NVMe PM9A1 |
| CryptexFixup | 1.0.5 | CPU sin AVX2 (Ventura+) |
| RestrictEvents | 1.1.7 | `revpatch=sbvmm` (actualizaciones en CPU no soportada) |
| AMFIPass | 1.4.1 | Para root patches de OCLP |
| KDKlessWorkaround | 1.0.0 | Polaris sin AVX2 antes del root patch |
| AppleIntelCPUPowerManagement(+Client) | 222.0.0 | Gestión de energía Ivy Bridge (OCLP) |
| VoodooTSCSync | 1.x | Sincroniza el TSC en el kernel |
| USBPorts-esc | 1.0 | Mapa USB EH01/EH02 (de esctech, `model` = MacPro7,1) |
| CtlnaAHCIPort | 341.0.2 | **Solo Tahoe** (Darwin 25). SATA X79/C602 `pci8086,1d02` con una personalidad añadida ([ver](06-problemas-conocidos.md#6-discos-sata-ii-timeouts-y-raid-imposible)) |

## Parches de kernel (de miramwh)

| Identifier | Min–Max kernel | Find → Replace | Count |
|---|---|---|---|
| `com.apple.iokit.IOPCIFamily` | 23.0.0 – | `4584e4754b` → `4584e4eb4b` | 1 |
| `kernel` | 21.0.0 – 24.99.99 | `48000000020000480000580000000f0000000000` → `…669066906690` | 3 |
| `kernel` | 21.0.0 – 24.99.99 | `480000800400000f0000000000` → `…669066906690` | 2 |

- **IOPCIFamily (Sonoma+)**: arregla la enumeración PCI en X79 (OCLP).
- **Non-monotonic**: anulan el `panic("Non-monotonic time…")` de `thread_quantum_expire/thread_unblock/thread_invoke/thread_dispatch`. El TSC no queda perfecto y Monterey+ hace panic por eso. **Solo Darwin 21–24**; para Tahoe están los 6 de la sección siguiente.

## Lo que añade Tahoe

La config de Tahoe es la de Sonoma que me funciona más lo siguiente, sacado de la [EFI de Tahoe de miramwh](https://github.com/miramwhr-create/MacHackvery/releases/tag/MacOS26Miramwh). **Todo lleva `MinKernel` 25.0.0 o 25.6.0**, así que en Sonoma (Darwin 23) no se aplica nada.

**Parches non-monotonic de Tahoe** (`kernel`, `MinKernel = MaxKernel = 25.6.0`, Count 1). Cada `Find` aparece exactamente una vez en los kernels de 25G241, 25G332 y 25G342:

| Parche | Find → Replace |
|---|---|
| `quantum_expire` | `4c39fe0f8715030000` → `4c39fe909090909090` |
| `check_monotonic` | `4839fe7701` → `4839fe9090` |
| `thread_unblock` | `4839c60f8770030000` → `4839c6909090909090` |
| `block_reason1` | `4c39e60f87f9040000` → `4c39e6909090909090` |
| `block_reason2` | `4d3ba6900400000f82c8040000` → `4d3ba690040000909090909090` |
| `thread_dispatch` | `4c2bbb900400000f8250020000` → `4c2bbb90040000909090909090` |

**Parches de OCLP para los root patches** (miramwh los aplica desde Darwin 20/22; aquí desde 25.0.0 para no cambiar Sonoma):

| Parche | Identifier / Base |
|---|---|
| Desactivar Library Validation | `kernel` / `_cs_require_lv` → `b800000000c3` |
| Desactivar `_csr_check` en la firma de vnodes | `com.apple.driver.AppleMobileFileIntegrity` / `_vnode_check_signature` |
| Desactivar la validación del root hash de APFS | `com.apple.filesystems.apfs` / `_authenticate_root_hash` → `b800000000c3`. miramwh lo añadió por un *root_hash mismatch* después del parche Polaris |

**`Kernel > Block`:** 11 entradas `Exclude` (`MinKernel` 25.0.0) copiadas de la EFI de miramwh para preparar Tahoe sin aceleración. Quedaron activadas después del parche Polaris; en este arranque OpenCore informó `Not Found` para las 11 y los kexts AMD cargaron igualmente. **No las desactivé** ([cap. 3](03-instalacion.md#5-quitar-la-configuración-de-instalación)).

**Lo que no copié de la EFI de miramwh, y por qué:**
- Su SMBIOS `iMacPro1,1` y el parche `agdpmod=pikera` asociado: me quedo con `MacPro7,1`, que Tahoe soporta.
- Su `SSDT-PM.aml`: es para un E5-1650 v2. Uso el mío.
- Su ACPI, mapa USB (`USBMapTahoe`, `USBInjectAll`) y kexts de su placa (PS2, `AHCIPortInjector`…): esta placa usa el ACPI de esctech y `USBPorts-esc`. `AppleUSBEHCI` sigue en 26.7.3.
- VoodooTSCSync 1.5.0: dejé la 1.1 que ya funciona aquí.

Los kexts son los mismos que en Sonoma, más `CtlnaAHCIPort` (solo Darwin 25). WhateverGreen no carga en Tahoe (`MaxKernel` 24.99.99).

## Quirks relevantes

- **Booter:** `AvoidRuntimeDefrag`, `EnableSafeModeSlide`, `EnableWriteUnprotector`, `FixupAppleEfiImages`, `ProvideCustomSlide`, `SetupVirtualMap`.
- **Kernel:** `AppleXcpmExtraMsrs`, `DisableIoMapper`, `DisableLinkeditJettison`, `PanicNoKextDump`, `PowerTimeoutKernelPanic`, `ProvideCurrentCpuInfo`, `SetApfsTrimTimeout = -1`.
- **UEFI:** **`TscSyncTimeout = 500000`** (log: `OCCPU: Completed TSC sync with code - Success`), `IgnoreInvalidFlexRatio`, `ReleaseUsbOwnership`, `RequestBootVarRouting`, `EnableVectorAcceleration`.
- **Arranque:** `LauncherOption = Full` (OpenCore crea y mantiene su entrada al frente del `BootOrder`; requiere `RequestBootVarRouting`), `HideAuxiliary = true`. `EFI/BOOT/.contentVisibility` (`Disabled`) oculta la propia ESP del selector.
- **Seguridad:** `SecureBootModel = Disabled`, `Vault = Optional`, `csr-active-config = 03080000`.

## boot-args

`-v -lilubetaall keepsyms=1 debug=0x100 msgbuf=1048576 alcid=11 ipc_control_port_options=0 -nokcmismatchpanic npci=0x3000 -amfipassbeta`

Esta es la config con la que **arranqué Tahoe después del parche**. Durante la instalación agregué `-amd_no_dgpu_accel` y lo quité desde CachyOS después del parche. Las 11 entradas `Kernel > Block` de AMD siguen activadas: OpenCore informó `Not Found` y los kexts de AMD cargaron. Ver [capítulo 3](03-instalacion.md#5-quitar-la-configuración-de-instalación).

| Arg | Por qué |
|---|---|
| `npci=0x3000` | Necesario en X79 para pasar la configuración PCI |
| `-amd_no_dgpu_accel` | **Solo para instalar:** lo agregué para llegar al login y trabajar por SSH; lo quité desde CachyOS después del parche Polaris. No viene en la config publicada ([ver](03-instalacion.md#5-quitar-la-configuración-de-instalación)) |
| `-amfipassbeta` | AMFIPass en versiones de macOS que no declara (Tahoe), como en la EFI de miramwh |
| `-lilubetaall` | Kexts en versiones de macOS no declaradas |
| `ipc_control_port_options=0` | Compatibilidad con root patches |
| `-v keepsyms=1 debug=0x100 msgbuf=1048576` | Depuración: no reiniciar en panic, símbolos legibles |
