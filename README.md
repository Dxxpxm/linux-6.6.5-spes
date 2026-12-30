# spes Kernel Project (Redmi Note 11 / SM6225 Bengal)

Flashable kernel boot image packer for **EvolutionX-17.0-20261130-spes-12.4-Official** (Android 13).

## 🎯 Deliverable

**6.18.67 GKI kernel (CronoXRemix)** — flashable, AVB-valid `anykernel665-boot.img`:
- `Linux version 6.18.67-cronoxremix-v1.0` — built from SanketRohilla `android_kernel_xiaomi_sm6225_6.18` (tapas-6.18.67, Clang 22 / LLD 22, Full LTO).
- gzip-packed kernel: 20,602,878 bytes; `ramdisk=0` (GKI model: init from `init_boot` / `vendor_boot`).
- Repacked from EvolutionX `boot.img` + AVB hash recomputed via `anykernel665.sh`.
- **SM6225 / Bengal SoC-level support**: GPU, display, WLAN, NFC, fingerprint, touch, camera, audio, thermal.
- Known gap: `qpnp-smb5` charger driver missing (charging may be limited).

Also includes the **verified 4.19.325-cip137 fallback kernel** from NablaSphere.

## Usage

1. Copy `boot.img` and `vendor_boot.img` from the EvolutionX ROM zip into this directory.
2. Run `bash anykernel665.sh` → produces `anykernel665-boot.img` (128 MB, AVB valid).
3. Flash: `fastboot flash boot anykernel665-boot.img` then `fastboot reboot`.
4. Verify: `adb shell uname -a` → expect `6.18.67-cronoxremix-v1.0`.

## Files

| File | Description |
|---|---|
| `anykernel665.sh` | AVB-aware boot repacker (kernel swap + AVB recompute) |
| `boot.img` | EvolutionX boot input (ANDROID! v3, 128 MB) |
| `vendor_boot.img` | EvolutionX vendor_boot input (cmdline + DTB) |
| `anykernel665-boot.img` | **Output: flashable 6.18.67 GKI kernel (AVB valid)** |
| `avb_verify.py` | Standalone AVB hash descriptor verifier |
| `KERNEL_BUILD_STATUS.md` | Full build log, hardware coverage, reproduction steps |
| `INSTALLATION.md` | Flashing & verification instructions |
| `CREDITS` | Required attribution list |

## Notes

- The repo name (`linux-6.6.5-spes`) is historical; the working kernel is **6.18.67**.
- The generic 6.6.5 tree in this checkout has no Bengal drivers — **do not flash it**.
- Source 6.18.67 kernel: `crono-noksu.zip` (NoKSU release) → extracted `Image` → gzipped.
- See `KERNEL_BUILD_STATUS.md` for full hardware coverage table, known gaps, and reproduction steps.