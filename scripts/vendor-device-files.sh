#!/bin/bash
# Copy files the Sailfish device config shares with other projects into
# device/droid-config-halium-tbx606f/sparse (committed copies, so builds do not
# depend on these sources). Re-run after the sources change.
#  - UT port rootfs-overlay: Android service overrides proven on this tablet
#  - X606 UT community port overlay (pinned input): USB rc override, gralloc stub
#  - Volla mimameid droid-config: MTK udev permissions
set -eu
P=/mnt/c/claude/tab_m10_sailfish/device/droid-config-halium-tbx606f/sparse
UT=/mnt/c/claude/tab_m10_ubuntu_touch/rootfs-overlay
X606=/home/pmos/ut/inputs/lenovo-x606-3d80035.tar.gz
VOLLA=$HOME/sfos/ref/droid-config-halium-mimameid/sparse
HO=usr/share/halium-overlay

mkdir -p "$P/$HO/vendor/etc/init/hw" "$P/$HO/vendor/lib64/hw" "$P/etc/udev/rules.d" "$P/usr/lib/systemd/system"
cp -v "$UT/$HO/vendor/etc/audio_policy_configuration.xml" "$P/$HO/vendor/etc/"
cp -v "$UT/$HO/vendor/etc/init/"*.rc "$P/$HO/vendor/etc/init/"
cp -v "$UT/usr/lib/systemd/system/tbx606-mcdi.service" "$P/usr/lib/systemd/system/"
# Waydroid: Codec2 ashmem pool + Android time zone (same fix as under UT)
mkdir -p "$P/usr/libexec/tbx606"
cp -v "$UT/usr/libexec/tbx606/waydroid-fix" "$P/usr/libexec/tbx606/"
cp -v "$UT/usr/lib/systemd/system/tbx606-waydroid-fix.path" "$UT/usr/lib/systemd/system/tbx606-waydroid-fix.service" "$P/usr/lib/systemd/system/"
chmod 755 "$P/usr/libexec/tbx606/waydroid-fix"

tar xzf "$X606" -O --wildcards "*/overlay/system/$HO/vendor/etc/init/hw/init.mt6765.usb.rc" > "$P/$HO/vendor/etc/init/hw/init.mt6765.usb.rc"
tar xzf "$X606" -O --wildcards "*/overlay/system/$HO/vendor/lib64/hw/gralloc.default.so" > "$P/$HO/vendor/lib64/hw/gralloc.default.so"
chmod 644 "$P/$HO/vendor/etc/init/hw/init.mt6765.usb.rc" "$P/$HO/vendor/lib64/hw/gralloc.default.so"

{ echo "# MediaTek device node permissions. Source: HelloVolla/droid-config-halium-mimameid"
  echo "# sparse/etc/udev/rules.d/70-mimameid.rules (MT6768; same MTK node names as MT6765)."
  cat "$VOLLA/etc/udev/rules.d/70-mimameid.rules"; } > "$P/etc/udev/rules.d/70-tbx606f.rules"

find "$P" -type f | sed "s|^$P||" | sort
