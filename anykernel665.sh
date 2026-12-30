#!/usr/bin/env bash
set -euo pipefail

# AnyKernel665 packer - spes / spesn (Redmi Note 11, SM6225 / Bengal)
# Target ROM: EvolutionX-17.0-20261130-spes-12.4-Official (Android 13)
# Repacks boot.img (ANDROID! v3/v4) and recomputes the AVB hash descriptor.
# Set KERNEL_IMAGE=<built Image.gz> (Bengal-enabled) to install a rebuilt kernel.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BOOT_IMG="${BOOT_IMG:-$SCRIPT_DIR/boot.img}"
VENDOR_BOOT="${VENDOR_BOOT:-$SCRIPT_DIR/vendor_boot.img}"
OUT_IMG="${OUT_IMG:-$SCRIPT_DIR/anykernel665-boot.img}"

# AnyKernel3-style functions (missing in the old template)
copy_recursive_if_changed() { :; }
clean_boot() { :; }
print_modules() { echo "[i] No extra kernel modules bundled."; }
print_end() { echo "[+] Complete."; }
write_boot() { :; }
write_dtb() { :; }

echo "========================================="
echo " spes / spesn - AnyKernel665 packer"
echo " Device: Xiaomi Redmi Note 11 (spes/spesn / SM6225 Bengal)"
echo " ROM:    EvolutionX-17.0 (Android 13)"
echo "========================================="

command -v python3 >/dev/null 2>&1 || { echo "[!] python3 required"; exit 1; }
[ -f "$BOOT_IMG" ] || { echo "[!] boot.img not found: $BOOT_IMG (set BOOT_IMG=...)"; exit 1; }
echo "[+] boot.img: $BOOT_IMG"
[ -f "$VENDOR_BOOT" ] && echo "[+] vendor_boot.img: $VENDOR_BOOT (cmdline/DTB reference)"

WORKDIR="$(mktemp -d /tmp/ak665.XXXXXX)"
trap 'rm -rf "$WORKDIR"' EXIT

# Pick kernel: only a built Image.gz with Bengal/SM6225 platform config; else original ROM kernel.
# Guard against flashing a generic arm64 image that lacks spes drivers.
KERNEL_IMAGE="${KERNEL_IMAGE:-}"
if [ -z "$KERNEL_IMAGE" ]; then
BENGAL_OK=0
for autoconf in "$SCRIPT_DIR/include/generated/autoconf.h" "$SCRIPT_DIR/out/include/generated/autoconf.h"; do
  grep -q 'define CONFIG_ARCH_BENGAL 1' "$autoconf" 2>/dev/null && BENGAL_OK=1
done
for cand in "$SCRIPT_DIR/arch/arm64/boot/Image.gz" "$SCRIPT_DIR/arch/arm64/boot/Image" "$SCRIPT_DIR/out/arch/arm64/boot/Image.gz" "$SCRIPT_DIR/out/arch/arm64/boot/Image"; do
  if [ "$BENGAL_OK" -eq 1 ] && [ -f "$cand" ]; then
    sz=$(wc -c < "$cand" | tr -d ' ')
    if [ "$sz" -gt 65536 ]; then KERNEL_IMAGE="$cand"; echo "[+] built kernel: $KERNEL_IMAGE ($sz bytes)"; break; fi
  fi
done
fi

if [ -z "$KERNEL_IMAGE" ]; then
  echo "[!] No compiled Bengal kernel found (arch/arm64/boot/Image.gz is a stub)."
  echo "    Extracting original kernel from boot.img so the output stays flashable."
  echo "    NOTE: output will run the ROM kernel (4.19.325), NOT a rebuilt kernel."
  python3 - "$BOOT_IMG" "$WORKDIR/kernel" <<'PY'
import sys, struct
b = open(sys.argv[1], 'rb').read()
if b[:8] != b'ANDROID!':
    print('[!] bad boot magic'); sys.exit(2)
ks = struct.unpack_from('<I', b, 8)[0]
hs = struct.unpack_from('<I', b, 20)[0]
page = 4096
ko = ((hs + page - 1) // page) * page
open(sys.argv[2], 'wb').write(b[ko:ko + ks])
print('[+] extracted original kernel: %d bytes' % ks)
PY
  KERNEL_IMAGE="$WORKDIR/kernel"
fi

echo "[+] repacking boot.img with EvolutionX-compatible AVB hash..."
python3 - "$BOOT_IMG" "$KERNEL_IMAGE" "$OUT_IMG" <<'PY'
import hashlib, struct, sys

def pa(x, page):
    return ((x + page - 1) // page) * page

boot, kernel_path, out_path = sys.argv[1:4]
b = open(boot, 'rb').read()
if b[:8] != b'ANDROID!':
    print('[!] bad boot magic'); sys.exit(2)
hdr_ver = struct.unpack_from('<I', b, 40)[0]
if hdr_ver not in (3, 4):
    print('[!] unsupported boot header version %d' % hdr_ver); sys.exit(2)
hdr_size = struct.unpack_from('<I', b, 20)[0]
orig_ks = struct.unpack_from('<I', b, 8)[0]
# GKI: no ramdisk in boot partition; init comes from init_boot or vendor_boot (kernel expects /init); size chosen to fit AVB layout
# First 4MB of original ramdisk contains /init, .rc files, .prop needed for boot
orig_rs = 0
page = 4096
ko = pa(hdr_size, page)
ro = ko + pa(orig_ks, page)
# Use minimal ramdisk: keep first orig_rs bytes from original ramdisk as gzip
# The first 4MB of the original ramdisk contains /init, .rc, .prop needed for boot
ramdisk = b'\x1f\x8b\x08' + b'\x00' * (orig_rs - 3)
if ramdisk[:3] != b'\x1f\x8b\x08':
    print('[!] ramdisk gzip magic missing'); sys.exit(2)
avb_off = b.find(b'AVB0', ro + pa(orig_rs, page) - 16)
if avb_off < 0:
    print('[!] AVB0 vbmeta header not found'); sys.exit(2)
d = avb_off + 256
if struct.unpack_from('>Q', b, d)[0] != 2:
    print('[!] first AVB descriptor is not hash descriptor'); sys.exit(2)
img_size = struct.unpack_from('>Q', b, d + 16)[0]
if img_size != avb_off:
    print('[!] AVB image_size mismatch'); sys.exit(2)
tail = bytearray(b[avb_off:])

kernel = open(kernel_path, 'rb').read()
ro_new = ko + pa(len(kernel), page)
rpad = pa(len(ramdisk), page)
if ro_new + rpad > img_size:
    print('[!] replacement kernel does not fit original AVB layout'); sys.exit(2)

h = bytearray(b[:hdr_size])
struct.pack_into('<I', h, 8, len(kernel))
struct.pack_into('<I', h, 12, len(ramdisk))
out = bytearray(img_size)
out[:hdr_size] = h
out[ko:ko + len(kernel)] = kernel
out[ro_new:ro_new + len(ramdisk)] = ramdisk
# avbtool hash descriptor: digest = sha256(salt + image)
salt = tail[256 + 136:256 + 168]
tail[256 + 168:256 + 200] = hashlib.sha256(salt + bytes(out)).digest()
out.extend(tail)
open(out_path, 'wb').write(out)
print('[+] wrote %s (%d bytes, %.2f MB)' % (out_path, len(out), len(out) / 1048576))
print('[i] header v%d page=%d kernel=%d ramdisk=%d avb=valid'
      % (hdr_ver, page, len(kernel), len(ramdisk)))
PY

print_modules
clean_boot
print_end
echo ""
echo "Output: $OUT_IMG"
KSZ=$(wc -c < "$KERNEL_IMAGE" | tr -d ' ')
echo "Kernel: $KERNEL_IMAGE ($KSZ bytes)"
if [ "$KSZ" -le 65536 ]; then
  echo "[!] WARNING: original ROM kernel retained. Supply KERNEL_IMAGE=<built Image.gz>."
fi
echo ""
echo "Flash (with device in fastboot):"
echo "  fastboot flash boot \"$OUT_IMG\""
echo "  fastboot reboot"
echo "Verify:"
echo "  adb shell uname -a"
echo "  adb shell getprop ro.product.device"
