# 5. Next steps

[Español](../es/05-proximos-pasos.md) · [Index](../../README.md)

## Tahoe 26.7.3 (25G342)

- [x] Checked miramwh's 6 non-monotonic patches against the 25G342 kernel (1 match each, same as 25G241).
- [x] Tahoe EFI: Sonoma config + miramwh's patches and blocks, limited to Darwin 25.
- [x] `nonmonotomic.sh` adapted to 25G342, no duplicates ([`docs/scripts/nonmonotomic-tahoe.sh`](../scripts/nonmonotomic-tahoe.sh)).
- [x] Backed up Sonoma's EFI to the Ventoy USB; no full system backup.
- [x] Booted Sonoma with the Tahoe EFI (unaccelerated pre-check).
- [x] Upgraded to 26.7.3 from System Settings > Software Update (I didn't use `startosinstall`).
- [x] First Tahoe boot on all 16 threads with the six preloaded non-monotonic patches; OpenCore logged `Success` for each.
- [x] Installed KDK 25G342 and ran the `26V2` Polaris patch over SSH (`--check` first).
- [x] Removed `-amd_no_dgpu_accel` from CachyOS; **did not disable** the 11 AMD `Kernel > Block` entries (OpenCore: `Not Found`). Confirmed 16 threads, RX 580 8 GB, Metal 2.
- [x] Measured Tahoe CPU frequency (`SSDT-PM`): ~3.21 GHz single-thread, ~2.76 GHz on 8 threads.
- [x] Booted Tahoe from the USB with the OpenCore 1.0.8 RELEASE variant and boot-args without `-v`.
- [ ] OpenCanopy picker: I saw the numbered text menu instead of GoldenGate. I added the missing `Font_1x.png` and `Font_2x.png` to the USB; the theme has not been retested. [Details](07-post-install.md).
- [ ] Publish the sanitized 1.0.8 EFI on the `tahoe` branch once the picker is resolved; what's published on GitHub is still 1.0.7 DEBUG.
- [ ] Check longer-term stability; tell miramwh the outcome.

## Still open from Sonoma

- [ ] Try `CpuTSCSync` instead of VoodooTSCSync.
- [ ] Check the `SSDT-PM` C3/C6 idle states.
- [ ] Full USB map and check audio/Ethernet.
- [ ] Move the EFI to the PM9A1 ESP.
