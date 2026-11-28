# 4. Diagnóstico: de panic a escritorio

[English](../en/04-troubleshooting.md) · [Índice](../../README.md)

Cada fila cambió **una sola cosa** respecto a la anterior.

| # | Síntoma | Causa | Arreglo |
|---|---|---|---|
| 1 | Panic a ~2.9 s: `AppleACPICPU::start` → `setCPUInterruptProperties` → `getKernelCPUNumber` (null deref). Solo arranca con `cpus=1` | TSC de los 15 núcleos secundarios ~623 ms por delante de CPU0 (BIOS); la CPU no tiene `TSC_ADJUST` | `TscSyncTimeout = 500000` (sincroniza en firmware, antes del kernel) |
| 2 | Panic `Non-monotonic time: last_dispatch …` en `_thread_unblock + 0x3f1` | El TSC queda casi sincronizado, pero Monterey+ revisa monotonicidad | Parches non-monotonic de miramwh (Darwin 21–24) |
| 3 | Se monta `macOS Base System`, `launchd` arranca y se cuelga para siempre en `[ PCI configuration begin ]` / `kIOPCIEnumerationWaitTime is 900` | Asignación de MMIO; nuestra ACPI de 1 socket sin `SSDT-UNC`; Above 4G | ACPI completa de esctech **y** Above 4G + ReBAR desactivados (`npci=0x3000` o MMIOH en cero por sí solos **no** bastaron) |
| 4 | Llega a la GUI, sin teclado ni mouse | Los renombres ACPI `EH01/EH02` dejaron sin efecto el `USBMap.kext` viejo (`EUSB/USBE`) | `USBPorts-esc.kext` con `model = MacPro7,1` |

## Mensajes normales (no son el problema)
`preboot: failed to get preboot device: 25`, `ignite() returned 25` (Recovery no tiene Preboot), `OSLaunchPolicyData`, `vm_shared_region_start_address() failed`.

## Lecciones
- `cpus=1` **no** sirve para instalar: es solo diagnóstico.
- Limitar núcleos en la BIOS tampoco arregló nada aquí; el problema era el TSC, no el número de núcleos.
- La placa **no** está mala: esctech arrancó Big Sur y Monterey en la misma X79 S7 con CpuTSCSync. Lo nuevo desde Monterey es el chequeo non-monotonic.
- El log DEBUG de OpenCore (`opencore-*.txt`) es la mejor prueba de qué config cargó y si la sincronización del TSC terminó.
- Para paniques que se borran en un segundo: grabar video y extraer cuadros con `ffmpeg`.
