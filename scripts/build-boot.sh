#!/bin/bash
# Build the Sailfish OS boot image for the TB-X606F `recovery` partition
# (dual-boot: Ubuntu Touch stays in `boot`).
#  - kernel: the UT port's build (same source, patches, toolchain) plus
#    kernel/sfos.fragment, device tree for recovery-slot boots
#  - ramdisk: the same Halium initrd as UT, with scripts/halium patched so it
#    boots /userdata/sailfish/rootfs.img and keeps Sailfish's Android /data in
#    /userdata/sailfish/android-data (UT's rootfs.img and android-data untouched)
# Output: ~/sfos/kbuild/out/sfos-boot.img
set -euo pipefail
P=/mnt/c/claude/tab_m10_sailfish
UT=/mnt/c/claude/tab_m10_ubuntu_touch
export WORK=$HOME/sfos/kbuild DL=/home/pmos/ut/inputs
export OUT=$WORK/out KERNEL_SUFFIX=-sfos EXTRA_FRAGMENTS=$P/kernel/sfos.fragment DTB_RECOVERY=1
export LD_LIBRARY_PATH=/home/pmos/src/lenovo/compat-lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
export CCACHE_DIR=/home/pmos/ut/ci-build/ccache   # share the UT build's compile cache
log() { printf '\033[1m==> %s\033[0m\n' "$*" >&2; }
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

[ "${SKIP_KERNEL:-0}" = 1 ] || bash "$UT/scripts/build-kernel.sh"
K=$OUT/kernel
grep -q '^CONFIG_L2TP_V3=y' "$K/config" || die "kernel config lacks sfos.fragment"
# modules.builtin for the rootfs (packaged by the device config, see build-pkg.sh)
bash "$P/scripts/kernel-modules-builtin.sh" >/dev/null

# Same base cmdline as the UT boot image
CMDLINE="bootopt=64S3,32N2,64N2 buildvariant=userdebug ${EXTRA_CMDLINE:-}"

R=$WORK/ramdisk; rm -rf "$R"; mkdir -p "$R/overlay/scripts" "$R/x"
cp -r "$UT/ramdisk-overlay/." "$R/overlay/"
# Recovery-slot boots: LK leaves the SCP (sensor hub) off and kernel patch 0001
# loads it from these initramfs files. They are this tablet's own scp1
# partition split into loader/firmware (UT port build-attic, not in git):
# proprietary, so local images only.
mkdir -p "$R/overlay/lib/firmware"
for f in tbx606-scp-loader.bin tbx606-scp-fw.bin; do
	[ -f "$UT/build-attic/lib/firmware/$f" ] || die "missing $UT/build-attic/lib/firmware/$f"
	cp "$UT/build-attic/lib/firmware/$f" "$R/overlay/lib/firmware/"
done
cp "$DL/initrd.img-touch-arm64" "$R/ramdisk.img"
( cd "$R/x" && gzip -dc "$R/ramdisk.img" | cpio -id --quiet scripts/halium )
H=$R/overlay/scripts/halium
sed -e 's|^\(\s*\)\[ `blkid $path -o value -s TYPE` = "ext4" \] && OPTIONS="data=journal,"$|\1OPTIONS=""  # tbx606: data=ordered (ext4 default)|' \
    -e 's|^\(\s*\)mount -o discard,$OPTIONS $path /tmpmnt$|\1mount -o noatime $path /tmpmnt  # tbx606: no online discard|' \
    -e 's|^identify_file_layout() {$|identify_file_layout() {\
	# tbx606 sailfish: boot /userdata/sailfish/rootfs.img (Android image inside it)\
	ANDROID_DATA_DIR=sailfish/android-data\
	if [ -e /tmpmnt/sailfish/rootfs.img ]; then\
		imagefile=/tmpmnt/sailfish/rootfs.img\
		file_layout="partition"\
		return\
	fi\
	halium_panic "tbx606 sailfish: /userdata/sailfish/rootfs.img not found"|' \
    -e 's|\${rootmnt}/userdata/android-data|${rootmnt}/userdata/${ANDROID_DATA_DIR:-android-data}|g' \
    "$R/x/scripts/halium" > "$H"
for m in 'tbx606: data=ordered' 'tbx606: no online discard' 'tbx606 sailfish: boot' 'userdata/${ANDROID_DATA_DIR:-android-data}'; do
	grep -qF "$m" "$H" || die "initrd scripts/halium changed: patch '$m' did not apply"
done
[ "$(grep -c 'userdata/android-data' "$H")" = 0 ] || die "unpatched android-data path left in scripts/halium"
chmod 755 "$R/overlay/scripts"; chmod 644 "$H"
find "$R/overlay" -type d -exec chmod 755 {} +
chmod 644 "$R/overlay/lib/firmware/"*.bin
( cd "$R/overlay" && find . | LC_ALL=C sort | cpio -o -H newc -R 0:0 --quiet | gzip -n >> "$R/ramdisk.img" )

mkbootimg --header_version 2 --pagesize 2048 \
	--base 0x40000000 --kernel_offset 0x00080000 --ramdisk_offset 0x11b00000 \
	--second_offset 0x00f00000 --tags_offset 0x07880000 --dtb_offset 0x07880000 \
	--kernel "$K/Image.gz-dtb" --ramdisk "$R/ramdisk.img" --dtb "$K/tbx606.dtb" \
	--cmdline "$CMDLINE" -o "$OUT/sfos-boot.img"
log "sfos-boot.img: kernel $(cat "$K/kernel.release"), cmdline: $CMDLINE"
ls -l "$OUT/sfos-boot.img"
