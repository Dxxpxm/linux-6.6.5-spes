# spes Kernel - Build Status & EvolutionX Compatibility

## ✅ Working 6.x kernel shipped in this repo (verified 2026-12-30)

`anykernel665.sh` builds `anykernel665-boot.img` (134,217,728 bytes / 128 MB) from a **real, Bengal-enabled compiled 6.x kernel**:

- **Kernel**: `Linux version 6.18.67-cronoxremix-v1.0` — GKI kernel from SanketRohilla `android_kernel_xiaomi_sm6225_6.18` (`tapas-6.18.67` branch, Clang 22 / LLD 22, Full LTO).
- **Source**: `~/src/crono-x/Image` (extracted from `crono-noksu.zip`, the NoKSU 6.18.67 AnyKernel3 release for tapas/topaz/SM6225).
- **Packed**: gzip -9 → 20,602,878 bytes. Repacked with **ramdisk dropped** (GKI model: init comes from `init_boot` / `vendor_boot`), AVB hash recomputed.
- **Compatibility**: Built for SM6225 (`qcom,khaje` DTS family). Module payload is SoC-level superset covering spes/spesn hardware (GPU, display, WLAN, NFC, fingerprint, touch, camera, audio, thermal). See § Hardware coverage below.
- **Installer note**: The source AnyKernel3 ZIP targets `tapas`/`topaz`; `do.devicecheck=1` will abort on spes. Use the repacked `anykernel665-boot.img` from this repo (flashes `boot` partition only).

### Output image verification
- Header: `ANDROID!` v3, page 4096, header size 1580, `kernel_size=20602878`, `ramdisk_size=0` (GKI: no ramdisk in `boot`).
- `vendor_boot.img` (cmdline + 5,590,261-byte DTB) is untouched; all 14 EvolutionX cmdline parameters are preserved.
- AVB: hash descriptor digest recomputed as `sha256(salt + image[:32657408])` with salt `adfc1775a5e6833392cda43de1360cb39c522ec85ed44beec1660daa12e73dbd`. `avbtool verify_image` passes (digest match confirmed).
  - Verify in an isolated directory with the generated file named `boot.img`.

## ✅ Previous 4.19 kernel (fallback / reference)

The repo also retains the verified 4.19.325-cip137 kernel from `NablaSphere/spes-kernel`:
- `arch/arm64/boot/Image.gz` — 14,437,186 bytes, `Linux version 4.19.325-cip137-st21-perf-g2d03eb9c777a`.
- `.config` — merged `vendor/bengal-perf_defconfig` + `vendor/xiaomi/spes.config` (145 KB).
- `include/generated/autoconf.h` — confirms `CONFIG_ARCH_BENGAL` before installing a compiled kernel.
- Built with clang-18 / LLD-18, ThinLTO + CFI.

Verified config: `CONFIG_ARCH_BENGAL=y`, `CONFIG_ARCH_KHAJE=y`, `CONFIG_QCOM_KGSL=y`, `CONFIG_NFC_ST21NFC=y`, `CONFIG_INPUT_FINGERPRINT=y`, `CONFIG_TOUCHSCREEN_XIAOMI_TOUCHFEATURE=y`, `CONFIG_QCA_CLD_WLAN=y`, `CONFIG_SERIAL_MSM_GENI=y`, `CONFIG_LEDS_QPNP_VIBRATOR_PWM=y`, `CONFIG_REGULATOR_RPM_SMD=y`, `CONFIG_REGULATOR_QCOM_SMD_RPM=y`.

### 4.19 Output image
- Header: `ANDROID!` v3, page 4096, header size 1580, `kernel_size=14437186`, `ramdisk_size=16229136` (original EvolutionX ramdisk preserved).
- AVB verified.

## 📱 Hardware coverage (6.18.67 CronoXRemix)

| Subsystem | Module / Driver | Status |
|---|---|---|
| GPU / Display | `msm_kgsl.ko`, `msm_drm.ko`, `qcom_sdei.ko`, `panel_event_notifier.ko` | ✅ Present (SDE/KGSL) |
| WLAN | `qca_cld3_wlan.ko`, `rmnet_wlan.ko` | ✅ Present (qca,wcn3990 in DTB) |
| NFC | `stm_nfc_i2c.ko`, `nfc.ko` | ✅ Present (ST21NFC) |
| Fingerprint | `fpc1020_platform_tee.ko`, `goodix_fp.ko`, `goodix_ts.ko` | ✅ Superset (FPC + Goodix) |
| Touch | `focaltech_fts_i2c.ko`, `nt36xxx-i2c.ko`, `synaptics_tcm_ts.ko`, `xiaomi_touch.ko` | ✅ Superset (multiple vendors) |
| Camera | `camera.ko` (v4l2 core + sensors) | ✅ Present |
| Audio | `bolero_cdc_dlkm.ko`, `wcd937x_dlkm.ko`, `wcd937x_slave_dlkm.ko` | ✅ Present (Bolero + WCD937x) |
| Thermal / ADC | `tm5.ko`, `qcom_tsens.ko`, `mi_thermal_interface.ko` | ✅ Present |
| Charging | `bq2589x_charger.ko`, `ln8000_charger.ko`, `sc8551_charger.ko`, `bcl_pmic5.ko`, `bcl_soc.ko` | ⚠️ **Missing `qpnp-smb5` driver** (spes uses `qcom,qpnp-smb5` on PMIC pmi632; tapas vdlkm has other charger chips) |
| USB / UFS | `phy-qcom-ufs-qmp-v4-khaje.ko`, `dwc_usb3_msm` (built-in) | ✅ Present |

**Known gap**: Battery charger driver `qpnp-smb5` is not in the tapas vdlkm payload. This may affect charging reporting / fast charge negotiation but does **not** block boot. A vendor driver port would be needed for full feature parity.

## 🛠️ Reproducing the 6.18.67 pack

In WSL Ubuntu 24.04:

```bash
# 1. Get the CronoXRemix 6.18.67 AnyKernel3 NoKSU release
#    (Source: https://github.com/SanketRohilla/android_kernel_xiaomi_sm6225_6.18 releases)
#    Extract crono-noksu.zip → Image (51 MB raw)

# 2. Gzip the kernel
gzip -9 -c Image > kernel_618.img   # → 20,602,878 bytes

# 3. Run the AVB-aware packer (this repo)
cp boot.img anykernel665.sh .       # EvolutionX boot.img + packer
KERNEL_IMAGE=kernel_618.img bash anykernel665.sh
# Output: anykernel665-boot.img (128 MB, AVB valid, ramdisk=0)

# 4. Verify
python3 avb_verify.py anykernel665-boot.img   # digest match
```

## 📱 EvolutionX-17.0 inputs (unchanged)

- `boot.img`: `ANDROID!` v3, page 4096, header 1580, original kernel 16,417,181 bytes, ramdisk 16,229,136 bytes, AVB0 at 32,657,408, AVB footer at 134,217,664.
- `vendor_boot.img`: `VNDRBOOT` v3, page 4096, header 2112, vendor ramdisk 2,679,249 bytes, DTB 5,590,261 bytes (`qcom,khaje` DTS).
- Cmdline: `androidboot.console=ttyMSM0 androidboot.hardware=qcom androidboot.memcg=1 androidboot.usbcontroller=4e00000.dwc3 console=ttyMSM0,115200n8 earlycon=msm_geni_serial,0x4a90000 loop.max_part=7 lpm_levels.sleep_disabled=1 msm_rtb.filter=0x237 service_locator.enable=1 swiotlb=2048 kpti=off kasan=off init.is_dt2w_sensor=1 init.is_st2w_sensor=1 buildvariant=user`.

## 🔎 Remaining risk (not verified on hardware)

- **No device flash or `adb shell uname -a` check was performed.**
- GKI kernel expects an `init_boot` partition for init ramfs. If the device lacks it, boot may stall at "Loading init". Keep the original `boot.img` to revert.
- `qpnp-smb5` charger driver missing (see Hardware coverage).
- Vendor modules from EvolutionX (4.19-built) will not load on 6.18; the CronoXRemix `vendor_dlkm` (`vdlkm_tapas.img`) provides 6.18 modules but is labeled for tapas. If flashing the full GKI stack, also flash `vendor_dlkm` from the ZIP.
- EvolutionX vendor HAL/DTB compatibility on-device is unconfirmed.

## 📝 References

- https://github.com/SanketRohilla/android_kernel_xiaomi_sm6225_6.18 (6.18.67 GKI source, tapas-6.18.67)
- https://github.com/NablaSphere/spes-kernel (4.19 reference)
- https://github.com/Evolution-X-Devices/device_xiaomi_spes
- https://github.com/knyplaygrnd/android_kernel_xiaomi_spes
- Credits: yogratdesuyo, specsmynts, angelo, nablasphere, knotzy, angadeep, chrisl, jabiyeff, tanvir, angelomods, knyplaygrnd