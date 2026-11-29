#!/bin/bash
# Reference only: fetch the source RPMs of Sailfish's Halium 11 middleware from
# the official OBS repo and extract their .spec files to ~/sfos/ref-specs/, so
# the Halium 9 packages can mirror them.
set -eu
R=https://repo.sailfishos.org/obs/nemo:/devel:/hw:/halium:/11/sailfish_latest_aarch64/src/
O=$HOME/sfos/ref-specs
mkdir -p "$O/srpm"
cd "$O/srpm"
curl -fsSL "$R" | grep -oE 'href="[^"]+\.src\.rpm"' | cut -d'"' -f2 | sed 's|^\./||' > list.txt
cat list.txt
while read -r f; do
	[ -f "$f" ] || curl -fsSL -o "$f" "$R$f"
	n=${f%%-[0-9]*}
	mkdir -p "$O/$n"
	(cd "$O/$n" && rpm2cpio "$O/srpm/$f" | cpio -idmu --quiet '*.spec' '*.inc' '_service' 2>/dev/null || true)
done < list.txt
find "$O" -maxdepth 2 -name '*.spec' | sort
