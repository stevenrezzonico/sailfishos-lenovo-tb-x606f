#!/bin/bash
# Reference repos (read-only templates) cloned to ~/sfos/ref/.
set -eu
R=$HOME/sfos/ref
mkdir -p "$R"
for u in https://github.com/HelloVolla/droid-config-halium-mimameid \
         https://github.com/HelloVolla/sailfish-release-halium-mimameid \
         https://github.com/HelloVolla/kernel-adaptation-halium-mimameid \
         https://github.com/sailfishos-open/droid-config-halium; do
	d=$R/$(basename "$u")
	[ -d "$d/.git" ] && git -C "$d" pull -q || git clone -q --depth 1 "$u" "$d"
	echo "$(basename "$u") $(git -C "$d" rev-parse --short HEAD)"
done
