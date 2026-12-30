# spes Kernel Project (Redmi Note 11 / SM6225 Bengal)

Flashable kernel boot image packer for **EvolutionX-17.0-20261130-spes-12.4-Official** (Android 13).

- Compiled kernel: `arch/arm64/boot/Image.gz` — Linux `4.19.325-cip137-st21-perf`, built from [NablaSphere/spes-kernel](https://github.com/NablaSphere/spes-kernel) with `vendor/bengal-perf_defconfig` + `vendor/xiaomi/spes.config` and Clang 18 / LLD 18.
- `anykernel665.sh` repacks EvolutionX `boot.img` (ANDROID! v3/v4), keeps the vendor ramdisk, cmdline and DTB, installs the Bengal kernel, and recomputes the AVB hash descriptor.
- Copy `boot.img` and `vendor_boot.img` from the ROM zip into this directory, then run `bash anykernel665.sh` and flash `fastboot flash boot anykernel665-boot.img`.
- See `KERNEL_BUILD_STATUS.md` for verification details and `INSTALLATION.md` for flashing steps.

> Note: despite the repository name, no public Linux 6.6.5 spes/Bengal source exists; this checkout's generic 6.6.5 tree has no Bengal drivers and must not be flashed. See `KERNEL_BUILD_STATUS.md`.
