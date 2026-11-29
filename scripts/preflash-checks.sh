#!/bin/bash
# Offline checks before the first flash (read-only):
#  1 device user in the image   2 ext4 features vs kernel 4.9
#  3 halium-overlay targets exist in the tablet's Android 9 vendor image
#  4 no closed Jolla-only packages that community images must not ship
D=${1:-$(ls -d "$HOME"/sfos/image/sfos-*/ | tail -1)}; D=${D%/}
IMG=$D/sailfish.img
VENDOR=/mnt/c/claude/tab_m10_ubuntu_touch/downloads/firmware-a9/a9/vendor.raw
D_() { /sbin/debugfs -R "$1" "$IMG" 2>/dev/null; }

echo "== 1. users"
D_ 'cat /etc/login.defs' | grep -E '^UID_(MIN|MAX)'
D_ 'cat /etc/passwd' | awk -F: '$3>=1000 && $3<65534'
D_ 'ls -l /home' | awk '{print $NF}' | grep -vE '^\.+$' | tr '\n' ' '; echo
grep -E '^(sailfish-setup|user-managerd|jolla-startupwizard|sailfish-device-encryption)' "$D/Jolla-tbx606f.packages"

echo "== 2. ext4 features"
/sbin/dumpe2fs -h "$IMG" 2>/dev/null | grep -E 'features|Inode size'

echo "== 3. overlay targets in vendor.raw"
for f in $(D_ 'ls -p /usr/share/halium-overlay' >/dev/null; /sbin/debugfs -R 'rdump /usr/share/halium-overlay /tmp' "$IMG" 2>/dev/null; cd /tmp/halium-overlay 2>/dev/null && find . -type f | sed 's|^\./||'); do
	case $f in
	vendor/*) p=${f#vendor/}; /sbin/debugfs -R "stat /$p" "$VENDOR" 2>/dev/null | grep -q Inode && r=ok || r=MISSING ;;
	*) r="(system path, not checked)" ;;
	esac
	echo "  $r  $f"
done
rm -rf /tmp/halium-overlay

echo "== 4. forbidden / closed packages"
grep -iE 'aliendalvik|appsupport|xt9|sailfish-eas|sailfish-maps|jolla-store|harbour-' "$D/Jolla-tbx606f.packages" || echo "  none"
