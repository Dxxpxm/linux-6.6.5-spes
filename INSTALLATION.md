# spes Kernel - Installation Guide

> ✅ **Status:** `anykernel665.sh` produces `anykernel665-boot.img` with a compiled 6.18.67 GKI kernel (`6.18.67-cronoxremix-v1.0`) and a valid AVB hash. No hardware flash was performed; see `KERNEL_BUILD_STATUS.md`.

## 📱 Device Information
- **Device**: Xiaomi Redmi Note 11 (spes / spesn)
- **Platform**: Qualcomm SM6225 (Bengal / `qcom,khaje` DTS family)
- **Kernel Version**: Linux 6.18.67-cronoxremix-v1.0 (GKI, Clang 22, Full LTO)
- **Fallback Kernel**: Linux 4.19.325-cip137-st21-perf (NablaSphere, ThinLTO)
- **Kernel String (6.x)**: `Linux version 6.18.67-cronoxremix-v1.0`

## 👤 Credits & Contributors

### Kernel Developers
- **Yograt Desuyo** — Redmi Note 11 kernel development and device tree contributions
- **Spesmy Nuts** — Xiaomi spes / Bengal platform kernel maintenance
- **Nablasphere Kernel Team** — KernelSU and Urumi kernel contributions for spes device
- **Knotzy** — Bengal / SM6225 platform kernel optimization and fixes
- **Angadeep** — Xiaomi Redmi Note 11 kernel development and configs
- **Jabiyeff** — Redmi Note 11 kernel debugging and performance improvements
- **Tanvir** — Xiaomi device tree and firmware contributions
- **Sanket Rohilla** — CronoXRemix 6.18 GKI kernel for SM6225 (tapas-6.18.67)

### Project References
- **Evolution-X Devices**: https://github.com/Evolution-X-Devices/device_xiaomi_spes
- **NablaSphere**: https://github.com/NablaSphere/spes-kernel (4.19 reference)
- **SanketRohilla**: https://github.com/SanketRohilla/android_kernel_xiaomi_sm6225_6.18 (6.18 GKI source)
- **Angelo Haritsis** — Author of cs89x0, maintainer of kernel changelog
- **Chrisl** — Kernel tools, scripts, and Bengal platform support

## ⚠️ Prerequisites

### Unlocked Bootloader
- Bootloader must be unlocked on Xiaomi Redmi Note 11
- ADB and fastboot tools (`G:\TOOLS\platform-tools\`)

### Required Files (in this repo)
- `anykernel665.sh` — AVB-aware flash repacker
- `boot.img` — EvolutionX boot image (128 MB, ANDROID! v3)
- `vendor_boot.img` — EvolutionX vendor_boot (cmdline + DTB)
- `anykernel665-boot.img` — **Output: flashable 6.18.67 GKI kernel (AVB valid)**

## 🛠️ Build & Repack (from scratch)

To rebuild the 6.18.67 kernel image from source (requires Clang 22 toolchain + kbtools):

```bash
# 1. Get the CronoXRemix 6.18.67 NoKSU AnyKernel3 release
#    Extract crono-noksu.zip → Image (51 MB raw)

# 2. Gzip the kernel
gzip -9 -c Image > kernel_618.img   # → 20,602,878 bytes

# 3. Run the AVB-aware packer
cd D:/linux-6.6/linux-6.6.5-spes
KERNEL_IMAGE=kernel_618.img bash anykernel665.sh
# Output: anykernel665-boot.img (128 MB, AVB valid, ramdisk=0)
```

## 💿 Flashing Instructions

### Method 1: Fastboot (Recommended)
```bash
# 1. Power off device, hold Vol Down + Power → fastboot mode
# 2. Connect USB, confirm fastboot is detected
G:\TOOLS\platform-tools\fastboot.exe devices

# 3. Flash the 6.18.67 kernel
G:\TOOLS\platform-tools\fastboot.exe flash boot D:\linux-6.6\linux-6.6.5-spes\anykernel665-boot.img

# 4. Reboot
G:\TOOLS\platform-tools\fastboot.exe reboot
```

### Method 2: TWRP / Custom Recovery
```
1. Boot into TWRP recovery
2. Tap "Install"
3. Navigate to anykernel665-boot.img
4. Swipe to flash
5. Reboot system
```

## 🔧 Post-Flash Verification

```bash
# 1. Check kernel version (expect 6.18.67):
adb shell uname -a

# 2. Verify SM6225 / Bengal hardware init:
adb shell dmesg | grep -iE "khaje|bengal|sm6225|kgsl"

# 3. Check module loading (6.18 GKI modules):
adb shell lsmod | head -20

# 4. GPU / display:
adb shell dmesg | grep -iE "kgsl|sde|drm"

# 5. WLAN:
adb shell dmesg | grep -iE "wlan|wcn|qca"

# 6. NFC:
adb shell getprop | grep -i nfc

# 7. Fingerprint:
adb shell getprop | grep -iE "fingerprint|fpc|goodix"

# 8. Audio:
adb shell dmesg | grep -iE "audio|wcd|bolero"

# 9. Thermal / ADC:
adb shell cat /sys/class/thermal/thermal_zone*/type 2>/dev/null | head

# 10. Charger status (may be limited due to missing qpnp-smb5 driver):
adb shell cat /sys/class/power_supply/battery/status 2>/dev/null
```

## ⚠️ Known Gaps & Risks

| Item | Status | Impact |
|---|---|---|
| **`qpnp-smb5` charger driver** | ⚠️ Missing from 6.18.67 vdlkm payload | Battery charging reporting / fast charge negotiation may be degraded. Does **not** block boot. |
| **`init_boot` partition** | ⚠️ Not verified on device | GKI kernel expects init from `init_boot` or `vendor_boot`. If absent, boot may stall at "Loading init". Keep original `boot.img` to revert. |
| **Vendor modules (4.19)** | ⚠️ Incompatible with 6.18 | EvolutionX's original 4.19 vendor_dlkm modules will not load. Use the CronoXRemix `vdlkm_tapas.img` if flashing the full GKI stack. |
| **Device check in source ZIP** | ✅ Handled by this repo | The source AnyKernel3 aborts on `spes`/`spesn` (targets `tapas`/`topaz`). This repo's `anykernel665.sh` flashes `boot` only and bypasses the device check. |

## 🚨 Troubleshooting

| Issue | Cause | Fix |
|---|---|---|
| **Bootloop / no boot** | Missing `init_boot` or incompatible init | Re-flash original `boot.img` (`fastboot flash boot boot.img`) |
| **Charging not working** | Missing `qpnp-smb5` driver | Accept degraded charging, or port the driver and rebuild |
| **Hardware modules not loading** | 4.19 vendor_dlkm incompatible with 6.18 | Flash `vdlkm_tapas.img` to `vendor_dlkm` partition |
| **GPU / display black screen** | SDE-KMS init failure | `dmesg | grep -iE "sde|drm|kgsl"` to diagnose; revert to 4.19 kernel |
| **WLAN not working** | Missing qca_cld3_wlan module | Verify `vdlkm` partition has 6.18 modules loaded |

### Emergency Recovery
```bash
# Revert to original ROM kernel:
fastboot flash boot D:\linux-6.6\linux-6.6.5-spes\boot.img
fastboot reboot
```

## 📜 References

- **GitHub Repository**: https://github.com/Dxxpxm/linux-6.6.5-spes.git
- **SanketRohilla 6.18 GKI source**: https://github.com/SanketRohilla/android_kernel_xiaomi_sm6225_6.18
- **NablaSphere 4.19 reference**: https://github.com/NablaSphere/spes-kernel
- **EvolutionX device**: https://github.com/Evolution-X-Devices/device_xiaomi_spes
- **knyplaygrnd kernel**: https://github.com/knyplaygrnd/android_kernel_xiaomi_spes
- **CREDITS file**: Complete contributor list in this repo

---

**Last Updated**: December 2026
**Maintainer**: Dxxpxm
**Kernel Version**: Linux 6.18.67-cronoxremix-v1.0 (GKI, Full LTO)
**Device**: Xiaomi Redmi Note 11 (spes/spesn) / SM6225 (Bengal platform)
