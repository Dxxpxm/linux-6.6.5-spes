# spes Kernel - Build Status & EvolutionX Compatibility

## ✅ Working kernel shipped in this repo (verified 2026-12-30)

`anykernel665.sh` now builds `anykernel665-boot.img` (134,217,728 bytes / 128 MB) from a **real, Bengal-enabled compiled kernel** shipped in this repository:

- `arch/arm64/boot/Image.gz` — 14,437,186 bytes, `Linux version 4.19.325-cip137-st21-perf-g2d03eb9c777a` built from `https://github.com/NablaSphere/spes-kernel` (`main`, clang-18 / LLD-18, ThinLTO + CFI).
- `.config` — merged `vendor/bengal-perf_defconfig` + `vendor/xiaomi/spes.config` (145 KB).
- `include/generated/autoconf.h` — used by `anykernel665.sh` to confirm `CONFIG_ARCH_BENGAL` before installing a compiled kernel.

Verified config: `CONFIG_ARCH_BENGAL=y`, `CONFIG_ARCH_KHAJE=y`, `CONFIG_QCOM_KGSL=y`, `CONFIG_NFC_ST21NFC=y`, `CONFIG_INPUT_FINGERPRINT=y`, `CONFIG_TOUCHSCREEN_XIAOMI_TOUCHFEATURE=y`, `CONFIG_QCA_CLD_WLAN=y`, `CONFIG_SERIAL_MSM_GENI=y`, `CONFIG_LEDS_QPNP_VIBRATOR_PWM=y`, `CONFIG_REGULATOR_RPM_SMD=y`, `CONFIG_REGULATOR_QCOM_SMD_RPM=y`.

### Output image verification
- Header: `ANDROID!` v3, page 4096, header size 1580, `kernel_size=14437186`, `ramdisk_size=16229136` (original EvolutionX ramdisk preserved).
- `vendor_boot.img` (cmdline + 5,590,261-byte DTB) is untouched; all 14 EvolutionX cmdline parameters are preserved.
- AVB: hash descriptor digest recomputed as `sha256(salt + image[:32657408])`. `avbtool verify_image` passes (`Successfully verified footer and NONE vbmeta struct`, `Successfully verified sha256 hash of boot.img`).
  - Note: `avbtool verify_image --image anykernel665-boot.img` checks the sibling `boot.img` because the descriptor's partition name is `boot`; verify in an isolated directory with the generated file named `boot.img`.

## ⚠️ Kernel version clarification

The repository name says `linux-6.6.5-spes`, but **no public Linux 6.6.5 source for spes/Bengal exists**. All linked sources (`NablaSphere/spes-kernel`, `knyplaygrnd/android_kernel_xiaomi_spes`, `Evolution-X-Devices/device_xiaomi_spes`) are 4.19-based; the ROM's own kernel is `4.19.325-Glossy-v0.9-cip136-st20-gff477c17291f`. This checkout is a partial vanilla 6.6.5 mirror with no Bengal/SM6225 vendor drivers: restoring core files from `linux-6.6.5.tar.xz` compiles a generic `Linux version 6.6.5` image, but `olddefconfig` drops `CONFIG_ARCH_BENGAL` and all vendor drivers. **Do not flash that generic 6.6.5 image.**

The shipped image is a real spes kernel (`4.19.325-cip137`) with full Bengal driver support, not 6.6.5.

## 🛠️ Reproducing the build

In WSL Ubuntu 24.04 with `clang-18`, `lld-18`, `llvm-18` symlinked into `~/bin` (`clang`, `ld.lld`, `llvm-ar`, `llvm-nm`, `llvm-objcopy`, etc.):

```bash
git clone --depth 1 https://github.com/NablaSphere/spes-kernel.git ~/src/nabla-spes
cd ~/src/nabla-spes
export PATH=$HOME/bin:$PATH ARCH=arm64 LLVM=1 LLVM_IAS=1
make O=~/spes-out vendor/bengal-perf_defconfig
scripts/kconfig/merge_config.sh -m -O ~/spes-out ~/spes-out/.config arch/arm64/configs/vendor/xiaomi/spes.config
make O=~/spes-out olddefconfig
make -j16 O=~/spes-out Image.gz
```

Then copy `~/spes-out/arch/arm64/boot/Image.gz`, `~/spes-out/.config`, and `~/spes-out/include/generated/autoconf.h` into this repo and run `bash anykernel665.sh`.

## 📱 EvolutionX-17.0 inputs (unchanged)

- `boot.img`: `ANDROID!` v3, page 4096, header 1580, original kernel 16,417,181 bytes, ramdisk 16,229,136 bytes, AVB0 at 32,657,408, AVB footer at 134,217,664.
- `vendor_boot.img`: `VNDRBOOT` v3, page 4096, header 2112, vendor ramdisk 2,679,249 bytes, DTB 5,590,261 bytes.
- Cmdline: `androidboot.console=ttyMSM0 androidboot.hardware=qcom androidboot.memcg=1 androidboot.usbcontroller=4e00000.dwc3 console=ttyMSM0,115200n8 earlycon=msm_geni_serial,0x4a90000 loop.max_part=7 lpm_levels.sleep_disabled=1 msm_rtb.filter=0x237 service_locator.enable=1 swiotlb=2048 kpti=off kasan=off init.is_dt2w_sensor=1 init.is_st2w_sensor=1 buildvariant=user`.

## 🔎 Remaining risk (not verified on hardware)

- No device flash or `adb shell uname -a` check was performed.
- `NablaSphere/spes-kernel` README targets AOSP-based ROMs (LineageOS, PixelOS, crDroid) and lists Murali device-tree ROMs as unsupported. Confirm EvolutionX-17.0 vendor HAL/DTB compatibility on-device before daily use; keep the original `boot.img` to revert.

## 📝 References
- https://github.com/NablaSphere/spes-kernel
- https://github.com/Evolution-X-Devices/device_xiaomi_spes
- https://github.com/knyplaygrnd/android_kernel_xiaomi_spes
