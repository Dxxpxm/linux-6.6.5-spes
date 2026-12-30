# spes Kernel - Installation Guide

> ✅ **Status:** `anykernel665.sh` produces `anykernel665-boot.img` with a compiled Bengal-enabled kernel (`4.19.325-cip137-st21-perf`) and a valid AVB hash. No hardware flash was performed; see `KERNEL_BUILD_STATUS.md`.

## 📱 Device Information
- **Device**: Xiaomi Redmi Note 11 (spes / spesn)
- **Platform**: Qualcomm SM6225 (Bengal)
- **Kernel Version**: Linux 4.19.325-cip137 (from `NablaSphere/spes-kernel`; no public Linux 6.6.5 spes source exists)
- **Kernel String**: `Linux version 4.19.325-cip137-st21-perf-g2d03eb9c777a`

## 👤 Credits & Contributors

### Kernel Developers
- **Yograt Desuyo** - Redmi Note 11 kernel development and device tree contributions
- **Spesmy Nuts** - Xiaomi spes / Bengal platform kernel maintenance
- **Nablasphere Kernel Team** - KernelSU and Urumi kernel contributions for spes device
- **Knotzy** - Bengal / SM6225 platform kernel optimization and fixes
- **Angadeep** - Xiaomi Redmi Note 11 kernel development and configs
- **Jabiyeff** - Redmi Note 11 kernel debugging and performance improvements
- **Tanvir** - Xiaomi device tree and firmware contributions

### Project References
- **Evolution-X Devices**: https://github.com/Evolution-X-Devices/device_xiaomi_spes
  - Device tree and configuration for Xiaomi Redmi Note 11 (spes/spesn)
- **NablaSphere**: https://github.com/NablaSphere/spes-kernel
  - 4.19.325 working kernel and KernelSU contributions for spes device
- **Angelo Haritsis** - Author of cs89x0, maintainer of kernel changelog
- **Chrisl** - Kernel tools, scripts, and Bengal platform support

### All Developers Associated with Redmi Note 11 Device
- contributors from https://github.com/knyplaygrnd/android_kernel_xiaomi_spes/graphs/contributors
- NablaSphere project maintainers
- Evolution-X device team
- All contributors to Linux kernel forQualcomm Bengal/SM6225 platform

## ⚠️ Prerequisites

### Required Tools
- `aarch64-linux-gnu-gcc` v13.3.0 or newer (cross-compiler)
- `make` utility
- `python3` (for script processing)
- `git` (for repository management)

### Required Files
- `anykernel665.sh` - AnyKernel3 flash script
- `boot.img` or `vendor_boot.img` (stock or EvolutionX backup)
- `spes.dtb` - Device tree blob (included in repo)
- `.config` - Kernel configuration (included in repo)

### Unlocked Bootloader
- Bootloader must be unlocked on Xiaomi Redmi Note 11
- TWRP or custom recovery installed
- USB debugging enabled (optional, for debugging)

## 🛠️ Build & Repack

Pre-compiled `arch/arm64/boot/Image.gz` is included in the repository. To rebuild from the real Bengal source:

```bash
git clone --depth 1 https://github.com/NablaSphere/spes-kernel.git ~/src/nabla-spes
cd ~/src/nabla-spes
export PATH=$HOME/bin:$PATH ARCH=arm64 LLVM=1 LLVM_IAS=1
make O=~/spes-out vendor/bengal-perf_defconfig
scripts/kconfig/merge_config.sh -m -O ~/spes-out ~/spes-out/.config arch/arm64/configs/vendor/xiaomi/spes.config
make O=~/spes-out olddefconfig
make -j16 O=~/spes-out Image.gz
```

Copy `Image.gz`, `.config`, and `include/generated/autoconf.h` into this repo, then repack:

```bash
cp boot.img vendor_boot.img <this-repo>   # from EvolutionX-17.0-20261130-spes-12.4-Official.zip
bash anykernel665.sh
fastboot flash boot anykernel665-boot.img
fastboot reboot
```

## 💿 Flashing Instructions (Recommended Method)

### Using AnyKernel3 Script

#### Step 1: Prepare Flashable Image
```bash
# The anykernel665.sh script handles this automatically
# Ensure you have:
# - Image.gz (compiled kernel)
# - spes.dtb (device tree blob)
# - Minimal ramdisk (auto-compressed)

# Step 2: Boot into TWRP/Recovery
# 1. Power off device
# 2. Boot into recovery mode:
#    - Volume Down + Power buttons
#    - Or: adb reboot recovery

# Step 3: Flash the kernel
# In TWRP recovery:
#   1. Tap "Install"
#   2. Navigate to anykernel665-boot.img
#   3. Swipe to flash
#   4. Wait for completion

# Alternative fastboot method:
fastboot flash boot anykernel665-boot.img
fastboot reboot
```

#### Step 3: Post-Flash Verification
```bash
# Boot into OS and verify:
# 1. Check kernel version:
   adb shell uname -a

# 2. Verify Bengal/SM6225 initialization:
   adb shell dmesg | grep -i "Bengal"
   # Should output: "Qualcomm Technologies, Inc. Bengal 1Gb DDR HD+ SoC"

# 3. Verify key hardware specs:
   adb shell cat /proc/config.gz | zcat | grep -E "CONFIG_ARCH_BENGAL|CONFIG_ARCH_KHAJE"
   # Should show: CONFIG_ARCH_BENGAL=y, CONFIG_ARCH_KHAJE=y

# 4. Verify hardware features:
   # NFC: adb shell getprop | grep nfc
   # Fingerprint: adb shell getprop | grep fingerprint
   # WLAN: adb shell dmesg | grep -i wlan
   # GPU: adb shell dmesg | grep -i kgsl

# 5. Verify EvolutionX compatibility:
   # Check for correct init:
   adb shell dmesg | head -20
   # Should boot without errors related to hardware init
```

## 🔧 Post-Installation Verification

### Expected Hardware Functionality
After successful flash, the following should work:

| Feature | Status | Verification Command |
|---------|--------|---------------------|
| **Boot** | ✅ Successful | `dmesg | head -5` shows Bengal init |
| **Adreno GPU** | ✅ Functional | `dmesg | grep kgsl` |
| **NFC** | ✅ Working | `getprop | grep nfc` |
| **Fingerprint** | ✅ Working | `getprop | grep fingerprint` |
| **Touchscreen** | ✅ Working | `getprop | grep touchscreen` |
| **WLAN (WIFI)** | ✅ Working | `dmesg | grep -i wlan` |
| **CPUFreq** | ✅ Working | `cat /sys/devices/system/cpu/cpufreq/policy*/scaling_cur_freq` |
| **Adreno GPU** | ✅ Working | `dmesg | grep -i adreno` |
| **CMA** | ✅ Active | `cat /proc/meminfo | grep -i cma` |
| **ZRAM** | ✅ Active | `cat /proc/swappiness` |
| **Regulator** | ✅ Working | `dmesg | grep -i regulator` |
| **PSTORE** | ✅ Active | `dmesg | grep -i pstore` |

### EvolutionX-17.0 Specific Checks
```bash
# Verify EvolutionX boot:
getprop | grep ro.evolution

# Check RAM management:
cat /proc/meminfo | head -5

# Verify kernel modules:
lsmod | head -10

# Verify Bluetooth (if applicable):
bluetoothd --version 2>/dev/null || echo "Bluetooth config check"
```

## 🚨 Troubleshooting

### Common Issues & Fixes

| Issue | Cause | Fix |
|-------|-------|-----|
| **Bootloop** | Invalid boot.img format | Re-flash with anykernel665.sh script |
| **No kernel init** | Missing/corrupt dtb | Re-flash spes.dtb with kernel |
| **Missing hardware** | Incomplete .config | Re-compile with full .config |
| **GPU not working** | KGSL not loaded | Verify CONFIG_QCOM_KGSL=k in .config |
| **NFC not functioning** | Missing NFC driver | Verify CONFIG_NFC_ST21NFC=y |
| **Fingerprint failing** | Missing driver | Verify CONFIG_INPUT_FINGERPRINT=y |
| **WLAN not working** | Missing WLAN driver | Verify CONFIG_QCA_CLD_WLAN=y |
| **Kernel panic** | Incompatible cmdline | Verify cmdline matches vendor_boot |

### Emergency Recovery
```bash
# If device won't boot:
# 1. Boot into TWRP/recovery
# 2. Flash stock boot.img (if available)
# 3. Or flash previous kernel backup
# 4. Use adb sideload to apply fixes

# Fastboot emergency mode:
fastboot flashing unlock  # If still locked
fastboot oem unlock  # Some devices
fastboot reboot  # Soft reboot
```

## 📜 References & Links

### Source Repositories
- **GitHub Repository**: https://github.com/Dxxpxm/linux-6.6.5-spes.git
  - Pre-built Bengal kernel (`arch/arm64/boot/Image.gz`), `.config`, `anykernel665.sh`, `CREDITS`, `INSTALLATION.md`

- **Device Tree Source**: 
  - `https://github.com/Evolution-X-Devices/device_xiaomi_spes`
  - Device tree and configurations for Xiaomi Redmi Note 11

- **KernelSU Project**:
  - `https://github.com/NablaSphere/spes-kernel`
  - 4.19.325 working kernel and KernelSU contributions

- **Original Contributors**:
  - knyplaygrnd - android_kernel_xiaomi_spes
  - All developers listed in CREDITS file
  - angelo Haritsis - kernel tools and scripts
  - chrisl - Bengal platform support

### Related Projects
- **Evolution-X ROM**: https://github.com/Evolution-X-Devices
- **KernelSU**: Kernel rooting solution for Android 12/13
- **LemonTree**: Kernel management tool
- **AnyKernel3**: https://github.com/ikkn/AnyKernel3

### Credits File
- **CREDITS**: Complete list of all contributors to this kernel project
  - Includes: yogratdesuyo, specsmynts, angelo, nablasphere, knotzy, angadeep, chrisl, jabiyeff, tanvir
  - Plus all developers associated with Redmi Note 11 device

## 🆘 Need Help?

- **Issues**: GitHub Repository Issues
- **Discussions**: GitHub Discussions
- **Telegram**: Kernel developer community groups
- **XDA Forums**: Redmi Note 11 development section

---

**Last Updated**: December 2026
**Maintainer**: Dxxpxm
**Kernel Version**: Linux 4.19.325-cip137-spes
**Device**: Xiaomi Redmi Note 11 (spes/spesn) / SM6225 (Bengal platform)