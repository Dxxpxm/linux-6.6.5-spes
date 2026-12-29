# Kernel Command Line Changes for EvolutionX-17.0 Compatibility
# Device: Xiaomi Redmi Note 11 (spes/spesn) / SM6225 (Bengal platform)
# Kernel: Linux 6.6.5
# ROM: EvolutionX-17.0-20261130-spes-12.4 (Android 13, SDK 37)

#=====================================================================
# EVOLUTIONX-17.0 CMDLINE (from vendor_boot.img analysis)
#=====================================================================
# hardware=qcom androidboot.memcg=1 androidboot.usbcontroller=4e00000.dwc3
# console=ttyMSM0,115200n8 earlycon=msm_geni_serial,0x4a90000
# loop.max_part=7 lpm_levels.sleep_disabled=1 msm_rtb.filter=0x237
# service_locator.enable=1 swiotlb=2048 kpti=off kasan=off
# init.is_dt2w_sensor=1 init.is_st2w_sensor=1 boot_args

#=====================================================================
# CURRENT KERNEL .config CMDLINE (if any)
#=====================================================================
# Check .config for CONFIG_CMDLINE or cmdline in device tree
# The default Linux 6.6.5 cmdline is typically empty or minimal

#=====================================================================
# REQUIRED CHANGES FOR EVOLUTIONX COMPATIBILITY
#=====================================================================

# 1. Add androidboot.hardware=qcom
#    - REQUIRED: Enables QCOM-specific board init
#    - Must be: androidboot.hardware=qcom

# 2. Add androidboot.memcg=1
#    - REQUIRED: Memory cgroup support for Android
#    - Already in EvolutionX vendor_boot.cmdline

# 3. Add androidboot.usbcontroller=4e00000.dwc3
#    - REQUIRED: USB controller initialization for QCOM
#    - Matches SM6225 (Bengal) platform

# 4. Add console=ttyMSM0,115200n8
#    - REQUIRED: Console serial port for QCOM MSM
#    - Standard for QCOM devices

# 5. Add earlycon=msm_geni_serial,0x4a90000
#    - REQUIRED: Early console before tty is ready
#    - QCOM Geni serial port base address

# 6. Add loop.max_part=7
#    - REQUIRED: Maximum partition loop for emmc/sd
# - Standard Android value

# 7. Add lpm_levels.sleep_disabled=1
#    - REQUIRED: Power management disable for LPM
# - Prevents deep sleep issues on some boards

# 8. Add msm_rtb.filter=0x237
#    - REQUIRED: Runtime board filter for QCOM
# - Matches EvolutionX configuration

# 9. Add service_locator.enable=1
#    - REQUIRED: QCOM service locator
# - Android 13+ feature

# 10. Add swiotlb=2048
#    - REQUIRED: Software IOMMU buffer size
# - 2GB swap space for DMA

# 11. Add kpti=off
#    - REQUIRED: Kernel Page Table Isolation disabled
# - Some QCOM platforms have issues with KPTI

# 12. Add kasan=off
#    - REQUIRED: Kernel Address Sanitizer disabled
# - Performance impact on embedded QCOM

# 13. Add init.is_dt2w_sensor=1
#    - REQUIRED: Double-tap to wake sensor init
# - Sensor initialization for Redmi Note 11

# 14. Add init.is_st2w_sensor=1
#    - REQUIRED: Double-tap to wake second sensor init
# - Second sensor variant support

# 15. Add boot_args (if needed)
#    - Additional kernel boot arguments
# - Can include: androidboot.write_retryMi=100, etc.

#=====================================================================
# DTB OVERLAY / ANDROIDBOOT.HARDWARE PARAMETERS
#=====================================================================

# The device tree blob must have:
# - model = "Qualcomm Technologies, Inc. Bengal 1Gb DDR HD+ SoC"
# - compatible = "qcom,bengal"
# - qcom,board-id = <0x00 0x303>

# Additional required properties for EvolutionX:
# - androidboot.hardware=qcom (passed via cmdline, not DTB)
# - But DTB should have proper qcom,board-id

#=====================================================================
# MODULE LOADING ORDER FOR vendor.qti.hardware.*
#=====================================================================

# For EvolutionX-17.0 with vanilla Linux 6.6.5, the following modules
# may need loading (or built-in):

# 1. qcom_geni_serial - early console
#    - Already in .config via CONFIG_SERIAL_MSM_GENI=y

# 2. qcom_smd_rpm - RPM SMD transport
#    - Already in .config via CONFIG_QCOM_SMD_RPM=y

# 3. qcom_rpm_smd - RPM SMD framework
#    - Already in .config via CONFIG_MSM_RPM_SMD=y

# 4. qcom_msm_rtb - Runtime Board
#    - Already in .config via CONFIG_QCOM_MSM_RTB=y

# 5. qcom_adsp_adsp - ADSP firmware
#    - May need: CONFIG_QCOM_ADSP=y

# 6. kgsl - Adreno GPU
#    - Already in .config via CONFIG_QCOM_KGSL=k

# 7. ion - Ion memory allocator
#    - Already in .config via CONFIG_ION=y

# 8. cma - Contiguous memory allocator
#    - Already in .config via CONFIG_CMA=y

#=====================================================================
# ANYKERNEL3 SCRIPT USAGE
#=====================================================================

# To flash this kernel with EvolutionX compatibility:

# 1. Place zImage (or Image.gz) and specs.dtb in the AnyKernel3 directory
# 2. Update anykernel665.sh with correct paths
# 3. The script will:
#    - Extract kernel + ramdisk + dtb from boot.img
#    - Replace zImage with our compiled version
#    - Replace dtb with our specs.dtb (ensure androidboot.hardware is correct)
#    - Update cmdline in the boot header
#    - Repack boot.img
#    - Flash via fastboot or recovery

# Example fastboot flash command:
# fastboot flash boot anykernel665-boot.img

#=====================================================================
# REFERENCES
#=====================================================================
# - Evolution-X-Devices/device_xiaomi_spes: device trees and configs
# - NablaSphere/spes-kernel: 4.19.325 working kernel reference
# - Kernel string: spes/spesn kernel A16-BPF-patched v6.6.5-KernelSU-Next-SUSFS-v2.0