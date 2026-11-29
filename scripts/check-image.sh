#!/bin/bash
# Sanity-check a built rootfs image (read-only, debugfs) and its mic log.
# Usage: check-image.sh [image dir]   (default: newest ~/sfos/image/sfos-*)
D=${1:-$(ls -d "$HOME"/sfos/image/sfos-*/ | tail -1)}
IMG=$D/sailfish.img
LOG=${D%/}.log
echo "== $IMG ($(du -h "$IMG" | cut -f1) used)"
echo "== mic warnings/errors:"
grep -aE 'Warning|Error|error:|failed|scriptlet' "$LOG" | grep -vE 'Retrieving|debuginfo' | sort | uniq -c | sort -rn | head -20
D_() { /sbin/debugfs -R "$1" "$IMG" 2>/dev/null; }
echo "== our packages:"
grep -E 'tbx606f|halium|gstreamer1.0-droid|jolla-camera|^libhybris(-libEGL)?\.|android-headers|qt5-qpa-hwcomposer|pulseaudio-modules-droid' "$D/Jolla-tbx606f.packages" | head -20
echo "== checks:"
printf 'android-rootfs.img: '; D_ 'stat /var/lib/lxc/android/android-rootfs.img' | grep -oE 'Size: [0-9]+' || echo MISSING
printf 'gbinder.conf: '; D_ 'cat /etc/gbinder.conf' | tr '\n' ' '; echo
printf 'vndservicemanager overlay (want none): '; D_ 'ls /usr/share/halium-overlay/vendor/bin' | tr -s ' \n' ' '; echo
printf 'wait_for_keymaster (want none): '; D_ 'stat /usr/lib/systemd/system/wait_for_keymaster.service' | head -1; echo
printf '.writable_image: '; D_ 'stat /.writable_image' | grep -q Inode && echo present || echo MISSING
printf 'wants links: '; D_ 'ls -l /usr/lib/systemd/system/multi-user.target.wants' | grep -oE '(wlan-module-load|tbx606-mcdi)\.service' | tr '\n' ' '; echo
printf 'compositor env: '; D_ 'cat /var/lib/environment/compositor/droid-hal-device.conf' | grep -c PLATFORM
echo "file modes (want 644 for units/config, 755 for scripts):"
for p in /usr/lib/systemd/system/wlan-module-load.service /etc/firejail/whitelist-common.local \
         /usr/libexec/tbx606/waydroid-fix /usr/bin/droid/droid-get-bt-address.sh; do
	printf '  %s %s\n' "$(D_ "stat $p" | grep -oE 'Mode: +[0-7]+' | grep -oE '[0-7]+$')" "$p"
done
printf 'users: '; D_ 'cat /etc/passwd' | awk -F: '$3>=1000 && $3<65534 {print $1":"$3}' | tr '\n' ' '; echo
