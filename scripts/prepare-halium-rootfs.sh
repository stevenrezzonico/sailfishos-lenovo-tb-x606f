#!/bin/bash
# Put the pinned Halium 9 android-rootfs.img into ~/sfos/src/halium-android-rootfs/
# for packages/halium-android-rootfs. Input comes from the UT port's input cache
# (/home/pmos/ut/inputs), verified against the UT port's inputs.lock.
set -eu
LOCK=/mnt/c/claude/tab_m10_ubuntu_touch/scripts/inputs.lock
DL=/home/pmos/ut/inputs
F=halium_halium_arm64.tar.xz
S=$HOME/sfos/src/halium-android-rootfs
want=$(awk -v f=$F '$1==f {print $2}' "$LOCK")
[ -f "$DL/$F" ] || { echo "missing $DL/$F (run the UT port's fetch-inputs first)"; exit 1; }
echo "$want  $DL/$F" | sha256sum -c -
mkdir -p "$S"
if [ ! -f "$S/android-rootfs.img" ]; then
	tar xJf "$DL/$F" -C "$S" --strip-components=5 system/var/lib/lxc/android/android-rootfs.img
fi
ls -ls "$S/android-rootfs.img"
