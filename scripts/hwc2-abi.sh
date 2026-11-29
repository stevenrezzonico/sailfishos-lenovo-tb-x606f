#!/bin/bash
# Compare libhybris's HWC2 compat-layer interface with the Halium 9 image's
# libhwc2_compat_layer.so (read-only investigation of the lipstick crash).
S=$HOME/sfos/src/libhybris/libhybris
H=$(find "$S" -name 'hwc2_compatibility_layer.h' | head -1)
echo "== header: $H"
git -C "$S/.." log --oneline -6 -- "$(realpath --relative-to="$S/.." "$H")"
grep -nE 'hwc2_compat_\w+ *\(' "$H" | sed 's/^/  /' | head -60
IMG=$HOME/sfos/src/halium-android-rootfs/android-rootfs.img
mkdir -p "$HOME/sfos/halium9"
/sbin/debugfs -R "dump /system/lib64/libhwc2_compat_layer.so $HOME/sfos/halium9/libhwc2_compat_layer.so" "$IMG" 2>/dev/null
echo "== Halium 9 libhwc2_compat_layer.so exports:"
nm -D --defined-only "$HOME/sfos/halium9/libhwc2_compat_layer.so" | awk '{print $3}' | grep hwc2_compat | sort | sed 's/^/  /'
# Which function contains a given offset (default: the lipstick crash, 0x18f34)?
OFF=${OFF:-0x18f34}
echo "== function containing $OFF:"
o=$((OFF))
nm -DC --defined-only -n "$HOME/sfos/halium9/libhwc2_compat_layer.so" | while read -r a t n; do
	[ $((16#$a)) -le $o ] && last="$a $n"
	[ $((16#$a)) -gt $o ] && break
done; echo "  $last"
objdump -d --start-address=$((o-0x40)) --stop-address=$((o+0x8)) "$HOME/sfos/halium9/libhwc2_compat_layer.so" | tail -20
