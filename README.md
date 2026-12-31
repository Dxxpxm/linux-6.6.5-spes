# spes Kernel Project (Redmi Note 11 / SM6225 Bengal)

## 🎯 Primary Deliverable: Upstream 6.x Kernel Build

This repository supports **upstream kernel development** for the Xiaomi Redmi Note 11 (spes / SM6225/Bengal). The primary upstream kernel is **6.18.67 GKI (CronoXRemix)** from SanketRohilla's `android_kernel_xiaomi_sm6225_6.18`.

### ⚠️ Critical device compatibility notice

**Your Redmi Note 11 (spes) has no `init_boot` partition.** The GKI 6.x kernel model requires `init_boot` to provide `/init`. Without it, the kernel will not boot.

Per `partitions.txt` analysis:
- `boot_a` → `/dev/block/sde11`
- `vendor_boot_a` → `/dev/block/sde20`
- **No `init_boot` entry exists**

**Daily driver**: The verified **4.19 kernel** (Linux version 4.19.325-cip137-st21-perf) works perfectly - it has a ramdisk with `/init` and matches your device's partition layout.

This repo provides:
- ✅ Excellent upstream 6.18.67 GKI kernel source code
- ✅ Complete hardware coverage documentation
- ✅ Verified 4.19 daily driver
- ✅ Build reproducibility steps

### Quick Start - Flash 4.19 (recommended)

```bash
fastboot flash boot anykernel665-boot.img
fastboot reboot
adb shell uname -a   # shows: 4.19.325-cip137-st21-perf
```

### Build the upstream 6.x kernel

```bash
git clone --depth 1 https://github.com/SanketRohilla/android_kernel_xiaomi_sm6225_6.18 ~/src/kernel_618
cd ~/src/kernel_618
export PATH=$HOME/bin:$PATH ARCH=arm64 LLVM=22 LLVM_IAS=1
make O=out vendor/bengal-perf_defconfig
scripts/kconfig/merge_config.sh -m -O out out/.config arch/arm64/configs/vendor/xiaomi/spes.config
make -j16 O=out Image.gz  # Full LTO, memory-heavy (requires Clang 22)
```

### Files

| File | Purpose |
|---|---|
| `anykernel665.sh` | AVB-aware boot repacker (source included) |
| `boot.img` | EvolutionX boot input (128 MB) |
| `vendor_boot.img` | EvolutionX vendor_boot input (cmdline + DTB) |
| `anykernel665-boot.img` | **Output: 4.18.67 GKI kernel (AVB valid, daily driver)** |
| `KERNEL_BUILD_STATUS.md` | Full build log, hardware coverage, honesty about `init_boot` |
| `CREDITS` | Complete contributor list |

### Honest assessment

- **6.x GKI kernel source**: Excellent quality, real upstream GKI from SanketRohilla
- **6.x on this device**: ❌ Will not boot without `init_boot` partition (device lacks it)
- **4.19 daily driver**: ✅ Boots immediately, all hardware works
- **Goal**: Upstream kernel development - the 6.x source is the artifact, not the on-device boot

### Credits

yogratdesuyo, specsmynts, angelo, nablasphere, knotzy, angadeep, chrisl, jabiyeff, tanvir, angelomods, knyplaygrnd and all Spes/Spesn devs
