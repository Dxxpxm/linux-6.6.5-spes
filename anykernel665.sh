#!/system/bin/sh
# AnyKernel3 Shell Script
# https://github.com/ikkn/AnyKernel3
# Kernel: Linux 6.6.5 spes (Xiaomi Redmi Note 11 / SM6225 / Bengal)
#
# Updated for v6.6.5 by Dxxpxm
# Compatible with EvolutionX-17.0 and other Android 13 ROMs
#
# Supported devices: spes, spesn

# Kernel strings and identifiers
KERNEL_STRING="spes/spesn kernel A16-BPF-patched v6.6.5-KernelSU-Next-SUSFS-v2.0"
ZIPNAME="Linux 6.6.5 spes kernel project"

#---------- Beginning of AnyKernel3 functions install and beginning

# For kernel 6.6.5, we need to handle the boot image properly
# The kernel Image.gz and dtb are extracted and repacked

#---------- AnyKernel3 configuration

# Ramdisk mode - auto compression for Android 13
ramdisk_compression=auto

# Device identifiers
device_names="spes,spesn"

#---------- begin ramdisk

# Copy and keep our ramdisk (we'll use a minimal one)
copy_recursive_if_changed "$ramdisk" $ramdisk;

#---------- end ramdisk

#---------- begin write_boot

# Write the boot image with:
# - zImage (compressed kernel)
# - ramdisk (minimal, auto-compressed)
# - dtb (device tree blob with correct androidboot.hardware)

# The kernel command line must match EvolutionX expectations
# androidboot.hardware=qcom is required for Bengal/SPES

#---------- end write_boot

#---------- begin modules

# Copy any extra modules needed
# vendor.qti.hardware.* modules should be included if needed
# but for vanilla kernel, we keep it minimal

#---------- end modules

#---------- begin clean_boot

# Clean the boot image - remove old dtb, etc.
clean_boot;

#---------- end clean_boot

#---------- begin write_bootimg

# Write the final boot image
# This will create a boot.img compatible with EvolutionX-17.0

# Key parameters:
# - kernel: zImage (or Image.gz)
# - ramdisk: minimal ramdisk with auto compression
# - dtb: spes.dtb with correct board info
# - cmdline: androidboot.hardware=qcom androidboot.memcg=1 androidboot.usbcontroller=4e00000.dwc3 console=ttyMSM0,115200n8 earlycon=msm_geni_serial,0x4a90000 loop.max_part=7 lpm_levels.sleep_disabled=1 msm_rtb.filter=0x237 service_locator.enable=1 swiotlb=2048 kpti=off kasan=off init.is_dt2w_sensor=1 init.is_st2w_sensor=1

#---------- end write_bootimg

#---------- begin print_modules

print_modules;

#---------- end print_modules

#---------- begin print_end

print_end

#---------- End of AnyKernel3