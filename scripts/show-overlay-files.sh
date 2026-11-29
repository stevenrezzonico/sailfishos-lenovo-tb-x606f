#!/bin/bash
# Print selected files of the X606 UT port overlay and of droid-config-halium.
T=/home/pmos/ut/inputs/lenovo-x606-3d80035.tar.gz
for f in overlay/system/etc/gbinder.conf overlay/system/lib/udev/rules.d/70-X606.rules \
         overlay/system/usr/lib/udev/rules.d/70-x606.rules overlay/system/usr/lib/udev/rules.d/99-zzz.rules \
         overlay/system/usr/share/halium-overlay/vendor/etc/init/hw/init.mt6765.usb.rc; do
	echo "=== x606: $f"
	tar xzf "$T" -O --wildcards "*/$f" | head -60
done
echo "=== droid-config-halium: etc/gbinder.conf"
cat "$HOME/sfos/src/droid-config-halium/sparse/etc/gbinder.conf"
echo "=== droid-config-halium vndservicemanager overlay:"
file "$HOME/sfos/src/droid-config-halium/sparse/usr/share/halium-overlay/vendor/bin/vndservicemanager"
