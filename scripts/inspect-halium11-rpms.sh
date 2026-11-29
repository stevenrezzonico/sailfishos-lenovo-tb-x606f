#!/bin/bash
# Reference only: download Sailfish's Halium 11 noarch RPMs (official OBS repo)
# and show their file lists, Provides/Requires and scriptlets, using rpm inside
# the Platform SDK. Output: ~/sfos/ref-rpms/*.txt
set -eu
R=https://repo.sailfishos.org/obs/nemo:/devel:/hw:/halium:/11/sailfish_latest_aarch64
O=$HOME/sfos/ref-rpms
mkdir -p "$O"
cd "$O"
for f in noarch/android-headers-11.0+master.20211010204307.df71a52-1.1.6.bso.noarch.rpm \
         noarch/community-adaptation-devel-0.0.4+halium.20251029175338.15.g0ab29b6-1.2.1.bso.noarch.rpm \
         noarch/halium-android-rootfs-11.0-1.8.1.bso.noarch.rpm \
         aarch64/droid-config-halium-1+main.20260609200158.89c2d46-1.5.1.bso.aarch64.rpm; do
	b=$(basename "$f")
	[ -f "$b" ] || curl -fsSL -o "$b" "$R/$f"
done
ls -l *.rpm
"$HOME/sfos/sdks/sfossdk/sdk-chroot" bash -s <<'EOF'
cd ~/sfos/ref-rpms
for r in *.rpm; do
	n=${r%%-[0-9]*}
	{ echo "### $r"; rpm -qp --provides "$r"; echo "--- requires"; rpm -qp --requires "$r";
	  echo "--- scripts"; rpm -qp --scripts "$r"; echo "--- files"; rpm -qlp "$r"; } > "$n.txt" 2>&1
	echo "$n: $(rpm -qlp "$r" | wc -l) files"
done
EOF
