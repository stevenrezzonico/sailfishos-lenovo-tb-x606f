#!/bin/bash
# Make a built rootfs image sparse and put install files on the Windows side
# (out/, git-ignored) for scripts/install-dualboot.sh.
# Usage: package-image.sh [image dir]   (default: newest ~/sfos/image/sfos-*)
set -eu
D=${1:-$(ls -d "$HOME"/sfos/image/sfos-*/ | tail -1)}
D=${D%/}
N=$(basename "$D")
WOUT=/mnt/c/claude/tab_m10_sailfish/out
mkdir -p "$WOUT"
# mic writes the image fully allocated; punch holes so copies move only data
sudo -n fallocate --dig-holes "$D/sailfish.img"
echo "image: $(du -h --apparent-size "$D/sailfish.img" | cut -f1) apparent, $(du -h "$D/sailfish.img" | cut -f1) data"
tar -C "$D" -cSf - sailfish.img | gzip -1 > "$WOUT/$N.rootfs.tar.gz"
cp "$HOME/sfos/kbuild/out/sfos-boot.img" "$WOUT/sfos-boot.img"
ls -l "$WOUT"
