# 5. Next steps

[Español](../es/05-proximos-pasos.md) · [Index](../../README.md)

## Tahoe 26.7.3 (25G342)

- [x] Check miramwh's 6 non-monotonic patches against the 25G342 kernel (1 match each, same as 25G241).
- [x] Tahoe EFI: Sonoma config + miramwh's patches and blocks, limited to Darwin 25.
- [x] `nonmonotomic.sh` adapted to 25G342, no duplicates ([`docs/scripts/nonmonotomic-tahoe.sh`](../scripts/nonmonotomic-tahoe.sh)).
- [ ] Back up the working Sonoma.
- [ ] Boot Sonoma with the Tahoe EFI (pre-check).
- [ ] Upgrade to 26.7.3 with `startosinstall`.
- [ ] First Tahoe boot on all 16 threads with the non-monotonic patches already in the EFI; if `Non-monotonic time` panics, one core in BIOS only as a fallback.
- [ ] Install KDK 25G342 and run the `26V2` Polaris patch (`--check` first).
- [ ] Drop `-amd_no_dgpu_accel` and disable the AMD `Kernel > Block` entries; confirm 16 threads and Metal.
- [ ] Measure the CPU clock (`SSDT-PM`) on Tahoe.
- [ ] Publish the result and tell miramwh (his MacHackvery table lists EXO273's Tahoe as ⚠️ WORKING).

## Still open from Sonoma

- [ ] Try `CpuTSCSync` instead of VoodooTSCSync.
- [ ] Check the `SSDT-PM` C3/C6 idle states.
- [ ] Full USB map and check audio/Ethernet.
- [ ] Move the EFI to the PM9A1 ESP.
