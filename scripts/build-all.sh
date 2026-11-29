#!/bin/bash
# Build the Halium 9 middleware packages in dependency order (or the ones named
# as arguments). Stops at the first failure.
set -eu
D=$(dirname "$0")
PKGS=${*:-android-headers libhybris qt5-qpa-hwcomposer-plugin pulseaudio-modules-droid-jb2q droid-config-halium halium-android-rootfs}
for p in $PKGS; do
	echo "######## $p"
	bash "$D/build-pkg.sh" "$p" > "$HOME/sfos/build-$p.log" 2>&1 || { echo "FAILED: $p"; tail -40 "$HOME/sfos/build-$p.log"; exit 1; }
	echo "ok: $p"
done
