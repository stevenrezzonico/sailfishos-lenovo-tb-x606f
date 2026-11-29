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
# Debug images only (DEBUG_SSH_PUBKEY=<public key file>): root SSH key over the
# USB developer network and a persistent journal. Never for published images.
if [ -n "${DEBUG_SSH_PUBKEY:-}" ]; then
	M=$(mktemp -d)
	sudo -n mount -o loop "$D/sailfish.img" "$M"
	sudo -n install -d -m 700 "$M/root/.ssh"
	sudo -n install -m 600 "$DEBUG_SSH_PUBKEY" "$M/root/.ssh/authorized_keys"
	sudo -n install -d "$M/etc/systemd/journald.conf.d" "$M/var/log/journal"
	printf '[Journal]\nStorage=persistent\n' | sudo -n tee "$M/etc/systemd/journald.conf.d/90-tbx606-debug.conf" >/dev/null
	sudo -n umount "$M"; rmdir "$M"
	N=$N-debug
	echo "debug image: root SSH key and persistent journal added"
fi
# mic writes the image fully allocated; punch holes so copies move only data
sudo -n fallocate --dig-holes "$D/sailfish.img"
echo "image: $(du -h --apparent-size "$D/sailfish.img" | cut -f1) apparent, $(du -h "$D/sailfish.img" | cut -f1) data"
tar -C "$D" -cSf - sailfish.img | gzip -1 > "$WOUT/$N.rootfs.tar.gz"
cp "$HOME/sfos/kbuild/out/sfos-boot.img" "$WOUT/sfos-boot.img"
ls -l "$WOUT"
