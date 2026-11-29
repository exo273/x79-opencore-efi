# 4. Troubleshooting: from panic to desktop

[Español](../es/04-diagnostico.md) · [Index](../../README.md)

In each row I changed **one thing** from the previous one.

| # | Symptom | Cause | Fix |
|---|---|---|---|
| 1 | Panic at ~2.9 s: `AppleACPICPU::start` → `setCPUInterruptProperties` → `getKernelCPUNumber` (null deref). Only boots with `cpus=1` | The 15 secondary cores' TSC is ~623 ms ahead of CPU0 (BIOS); the CPU has no `TSC_ADJUST` | `TscSyncTimeout = 500000` (firmware-side sync, before the kernel) |
| 2 | `Non-monotonic time: last_dispatch …` panic in `_thread_unblock + 0x3f1` | TSC is nearly in sync, but Monterey+ checks monotonicity | miramwh's non-monotonic patches (Darwin 21–24) |
| 3 | `macOS Base System` mounts, `launchd` starts, then hangs forever at `[ PCI configuration begin ]` / `kIOPCIEnumerationWaitTime is 900` | MMIO allocation; my 1-socket ACPI without `SSDT-UNC`; Above 4G | esctech's full ACPI **and** Above 4G + ReBAR disabled (`npci=0x3000` or zeroed MMIOH alone did **not** help) |
| 4 | Reaches the GUI, no keyboard or mouse | The `EH01/EH02` ACPI renames made the old `USBMap.kext` (`EUSB/USBE`) stop matching | `USBPorts-esc.kext` with `model = MacPro7,1` |

## Normal messages (not the problem)

`preboot: failed to get preboot device: 25`, `ignite() returned 25` (Recovery has no Preboot), `OSLaunchPolicyData`, `vm_shared_region_start_address() failed`.

## Lessons

- `cpus=1` is **not** a way to install; it is diagnostics only.
- Limiting cores in the BIOS didn't fix anything for me either; the problem was the TSC, not the core count.
- The board is **not** faulty: esctech booted Big Sur and Monterey on the same X79 S7 with CpuTSCSync. What's new since Monterey is the non-monotonic check.
- OpenCore's DEBUG log (`opencore-*.txt`) is the best proof of which config loaded and whether TSC sync completed.
- For panics that vanish in a second: I recorded video and pulled frames with `ffmpeg`.
