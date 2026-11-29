#!/bin/bash
# Extract scripts/halium from the UT Halium initrd and show how it finds the rootfs.
set -eu
X=$HOME/sfos/initrd-ut
rm -rf "$X"; mkdir -p "$X"
cd "$X"
gzip -dc /mnt/c/claude/tab_m10_ubuntu_touch/downloads/initrd/initrd.img-touch-arm64 | cpio -id --quiet scripts/halium
grep -nE 'systempart|datapart|rootfs\.img|ubuntu\.img|system\.img|android-rootfs|identify_|_syspart|halium_lowerdir|^[a-z_]+\(\)' scripts/halium | head -70
