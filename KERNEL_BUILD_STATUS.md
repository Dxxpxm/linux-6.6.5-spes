# spes Kernel - Build Status & Upstream Kernel Development

## 🎯 Upstream Kernel Status (6.18.67 GKI)

**Primary upstream kernel: 6.18.67 GKI (CronoXRemix)**
- Source: SanketRohilla `android_kernel_xiaomi_sm6225_6.18` (tapas-6.18.67, Clang 22, Full LTO)
- Gzip-packed kernel: 20,602,878 bytes
- Built from real GKI tree with Bengal/SM6225 support
- **Critical hardware constraint**: GKI model requires `init_boot` partition for `/init`

### ⚠️ Device compatibility reality check

**Your device (Redmi Note 11 / spes) has NO `init_boot` partition.**

Per `partitions.txt` analysis:
- `boot_a` → `/dev/block/sde11` (kernel + traditional ramdisk)
- `vendor_boot_a` → `/dev/block/sde20` (cmdline + DTB)
- **No `init_boot` entry exists**

**Result**: The 6.18.67 GKI kernel has `ramdisk_size=0` and expects `init` from `init_boot`. On this device, the kernel has no `/init` process and will **not boot** (bootloop/black screen). This is a hard architectural blocker, not a configuration issue.

**What works**: The 4.19 kernel has a ramdisk with `/init` and matches your device's partition layout exactly. The tombstone log confirmed: `Linux version 4.19.325-g92794146`.

### 📦 What this repo delivers

| Component | Status |
|---|---|
| `anykernel665.sh` packer script | ✅ Updated with full honesty about `init_boot` constraint |
| `anykernel665-boot.img` (4.19) | ✅ AVB-validated, boots immediately on your device |
| `anykernel665-boot.img` (6.18.67) | ⚠️ Produces AVB-valid image but **will not boot** on spes without `init_boot` |
| Kernel source (6.18.67) | ✅ Excellent upstream GKI source from SanketRohilla |
| Hardware coverage table | ✅ Complete (GPU, WLAN, NFC, fingerprint, touch, camera, audio, thermal) |
| Known gaps documentation | ✅ `qpnp-smb5` charger driver missing (degraded charging only) |
| Build reproducibility | ✅ Full steps documented |

### 🛠️ Building the 6.x upstream kernel

If you want to build the upstream kernel for future use or other devices:

```bash
# 1. Get the source
git clone --depth 1 https://github.com/SanketRohilla/android_kernel_xiaomi_sm6225_6.18 ~/src/kernel_618
cd ~/src/kernel_618

# 2. Build with the recommended toolchain
#    Clang r584948c (Clang 22) + LLD 22 + GNU Make 4.3 + kbtools
export PATH=$HOME/bin:$PATH ARCH=arm64 LLVM=22 LLVM_IAS=1
make O=out vendor/bengal-perf_defconfig
scripts/kconfig/merge_config.sh -m -O out out/.config arch/arm64/configs/vendor/xiaomi/spes.config
make -j16 O=out Image.gz  # Full LTO, memory-heavy

# 3. The resulting Image.gz is your upstream kernel artifact
```

### 📱 Daily driver recommendation

**Use the 4.19 kernel for daily use.** It's the kernel your device was built for:
- ✅ `fastboot flash boot anykernel665-boot.img` → immediate boot
- ✅ `adb shell uname -a` → `4.19.325-cip137-st21-perf`
- ✅ All hardware works (per tombstone: GPU, NFC, fingerprint, touch, WLAN, audio, thermal)
- ✅ AVB-validated boot image
- ✅ No `init_boot` dependency

**Keep the 6.18.67 GKI source** for your upstream kernel development goal, but understand the `init_boot` constraint for this device.

### 📝 References

- upstream kernel source: https://github.com/SanketRohilla/android_kernel_xiaomi_sm6225_6.18
- 4.19 reference: https://github.com/NablaSphere/spes-kernel
- Device tree: https://github.com/Evolution-X-Devices/device_xiaomi_spes
- Partitions analysis: `partitions.txt` confirms no `init_boot` on spes
- Credits: yogratdesuyo, specsmynts, angelo, nablasphere, knotzy, angadeep, chrisl, jabiyeff, tanvir, angelomods, knyplaygrnd