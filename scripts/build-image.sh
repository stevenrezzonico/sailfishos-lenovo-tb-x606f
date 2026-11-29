#!/bin/bash
# Build the Sailfish OS root filesystem image (ext4) with mic in the Platform SDK.
# Output: ~/sfos/image/<name>/ with the loop image (becomes
# /userdata/sailfish/rootfs.img on the tablet).
set -eu
P=/mnt/c/claude/tab_m10_sailfish
RELEASE=${RELEASE:-5.1.0.11}
NAME=sfos-tbx606f-$RELEASE-$(date +%Y%m%d%H%M)
O=$HOME/sfos/image
mkdir -p "$O"
# the SDK chroot sees $HOME but not /mnt/c
cp "$P/image/Jolla-tbx606f.ks" "$O/Jolla-tbx606f.ks"
"$HOME/sfos/sdks/sfossdk/sdk-chroot" bash -s "$RELEASE" "$NAME" "$O" <<'EOF'
set -eu
RELEASE=$1 NAME=$2 O=$3
cd "$O"
# refresh the local repo's metadata (mb2's output dir may lag behind)
createrepo_c -q --update "$HOME/sfos/rpms"
sudo mic create loop --arch=aarch64 \
	--tokenmap=ARCH:aarch64,RELEASE:$RELEASE,LOCALREPO:$HOME/sfos/rpms \
	--record-pkgs=name,url --outdir="$O/$NAME" \
	"$O/Jolla-tbx606f.ks" 2>&1 | tee "$O/$NAME.log" | tail -30
ls -l "$O/$NAME"
EOF
bash "$(dirname "$0")/package-image.sh" "$O/$NAME"
