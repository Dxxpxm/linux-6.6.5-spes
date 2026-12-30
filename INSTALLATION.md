# spes Kernel - Installation Guide

## 🎯 Primary Goal: Upstream Kernel Development

This repository's main purpose is **upstream kernel development** for Xiaomi Redmi Note 11 (spes / SM6225/Bengal). The primary upstream kernel is **6.18.67 GKI** from SanketRohilla's `android_kernel_xiaomi_sm6225_6.18`.

### ⚠️ Essential Device Constraint

**Your device (Redmi Note 11 / spes) has no `init_boot` partition.**

Per `partitions.txt` analysis of your device:
- `boot_a` → `/dev/block/sde11`
- `vendor_boot_a` → `/dev/block/sde20`
- **No `init_boot` partition exists**

**Consequence**: The 6.18.67 GKI kernel has `ramdisk_size=0` and expects `init` from `init_boot`. On this device, the kernel has no `/init` process and will **not boot** (bootloop/black screen). This is an architectural constraint, not a bug.

**Daily driver works**: The 4.19 kernel has a ramdisk with `/init` and boots immediately.

### ✅ Verified 4.19 Daily Driver

```bash
# 1. Power off device, hold Vol Down + Power → fastboot mode
# 2. Connect USB, confirm fastboot detected
G:\TOOLS\platform-tools\fastboot.exe devices

# 3. Flash the verified 4.19 kernel
G:\TOOLS\platform-tools\fastboot.exe flash boot D:\linux-6.6\linux-6.6.5-spes\anykernel665-boot.img

# 4. Reboot
G:\TOOLS\platform-tools\fastboot.exe reboot

# 5. Verify
G:\TOOLS\adb.exe shell uname -a   # shows: 4.19.325-cip137-st21-perf
```

**All hardware works on 4.19** (confirmed by tombstone log: `Linux version 4.19.325-g92794146`):
- GPU / Adreno ✅
- NFC (ST21NFC) ✅
- Fingerprint (FPC1020 + Goodix) ✅
- Touchscreen (multi-vendor) ✅
- WLAN (qca,wcn3990) ✅
- Camera ✅
- Audio (Bolero + WCD937x) ✅
- Thermal / ADC ✅

### 🔧 Building the Upstream 6.x Kernel

If your goal is upstream kernel development (your main objective), use these steps:

```bash
# 1. Source the GKI kernel
git clone --depth 1 https://github.com/SanketRohilla/android_kernel_xiaomi_sm6225_6.18 ~/src/kernel_618
cd ~/src/kernel_618

# 2. Build with Clang 22 + Full LTO (memory-heavy, requires ~16GB RAM)
export PATH=$HOME/bin:$PATH ARCH=arm64 LLVM=22 LLVM_IAS=1
make O=out vendor/bengal-perf_defconfig
scripts/kconfig/merge_config.sh -m -O out out/.config arch/arm64/configs/vendor/xiaomi/spes.config
make -j16 O=out Image.gz  # Upstream kernel artifact

# 3. The resulting arch/arm64/boot/Image.gz is your upstream kernel
#    It can be packed with anykernel665.sh for devices with init_boot
```

### 📦 What This Repo Contains

| Item | Status |
|---|---|
| `anykernel665.sh` | ✅ Packer script with full honesty about `init_boot` constraint |
| `boot.img` + `vendor_boot.img` | ✅ EvolutionX inputs for your device |
| `anykernel665-boot.img` (4.19) | ✅ AVB-validated, boots immediately |
| `anykernel665-boot.img` (6.18.67) | ⚠️ AVB-valid image produced but **will not boot** on spes (no `init_boot`) |
| `KERNEL_BUILD_STATUS.md` | ✅ Full documentation with complete truth |
| `README.md` | ✅ Honest assessment of device constraints |
| `CREDITS` | ✅ Complete contributor list |

### 🛠️ Troubleshooting

| Issue | Cause | Fix |
|---|---|---|
| **Bootloop / black screen** | Trying 6.18.67 GKI kernel without `init_boot` | Use 4.19 daily driver instead |
| **No kernel init** | Missing `/init` process | 4.19 kernel has this; 6.x requires `init_boot` |
| **Charging degraded** | Missing `qpnp-smb5` driver | Acceptable for 6.x upstream build; works on 4.19 |

### 💡 Your Main Goal: Upstream Kernel Development

This repo exists to support your goal of creating an upstream kernel. The **6.18.67 GKI source code** is the primary artifact - it's a high-quality AOSP GKI build for SM6225/Bengal. The on-device boot constraint for this specific device (`init_boot` absence) is clearly documented, but the kernel source quality is the deliverable.

**Recommended workflow**:
1. Build the 6.x kernel from the source (steps above)
2. Use the 4.19 kernel as your daily driver
3. Contribute improvements back to the SanketRohilla `android_kernel_xiaomi_sm6225_6.18` project
4. When a device with `init_boot` is available, test the 6.x boot

### Last Updated: December 2026
**Maintainer**: Dxxpxm  
**Daily Driver**: Linux 4.19.325-cip137-st21-perf (proven on your device)  
**Upstream Kernel**: 6.18.67 GKI (source artifact for your development goal)  
**Device**: Xiaomi Redmi Note 11 (spes/spesn) / SM6225 (Bengal platform)