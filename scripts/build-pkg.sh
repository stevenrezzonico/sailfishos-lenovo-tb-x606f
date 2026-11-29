#!/bin/bash
# Build one package in the Platform SDK with mb2.
# Usage: build-pkg.sh <name>   (source: ~/sfos/src/<name>; spec: packages/<name>/<name>.spec
#                               in this project if present, else the source's rpm/*.spec)
# RPMs are collected in ~/sfos/rpms/ (mb2 --output-dir), which mb2 also searches
# for build dependencies of later builds.
set -eu
N=$1
P=/mnt/c/claude/tab_m10_sailfish
SRC=$HOME/sfos/src/$N
OUT=$HOME/sfos/rpms
T=SailfishOS-latest-aarch64
mkdir -p "$OUT"
# Device packages live in this project (device/<name>): assemble a fresh source
# tree with the shared droid-hal-configs as droid-configs-device/ and the unit
# symlinks from links.list.
if [ -d "$P/device/$N" ]; then
	rm -rf "$SRC"; mkdir -p "$SRC"
	cp -a "$P/device/$N/." "$SRC/"
	cp -a "$HOME/sfos/src/droid-hal-configs" "$SRC/droid-configs-device"
	if [ -f "$SRC/links.list" ]; then
		grep -vE '^\s*(#|$)' "$SRC/links.list" | while read -r tgt lnk; do
			mkdir -p "$SRC/sparse/$(dirname "$lnk")"
			ln -sfn "$tgt" "$SRC/sparse/$lnk"
		done
	fi
	# built-in driver list of the Sailfish kernel (scripts/build-boot.sh) plus
	# kmod's indexes, so libkmod (systemd-modules-load) knows e.g. veth and
	# xt_CHECKSUM are built in. Sailfish has no depmod; the build host's is used.
	KB=$HOME/sfos/kbuild/out/kernel
	if [ -f "$KB/modules.builtin" ] && [ -f "$KB/kernel.release" ]; then
		KR=$(cat "$KB/kernel.release")
		mkdir -p "$SRC/sparse/lib/modules/$KR"
		cp "$KB/modules.builtin" "$SRC/sparse/lib/modules/$KR/"
		/sbin/depmod -b "$SRC/sparse" "$KR"
	fi
	# file modes: everything on /mnt/c shows as 0777 (systemd then warns
	# "marked executable"), so normalise, then mark the executables
	find "$SRC/sparse" -type d -exec chmod 755 {} +
	find "$SRC/sparse" -type f -exec chmod 644 {} +
	find "$SRC/sparse" -type f \( -path '*/bin/*' -o -path '*/libexec/*' -o -name '*.sh' \) -exec chmod 755 {} +
fi
# spec-only packages (no upstream source tree)
[ -d "$SRC" ] || { [ -d "$P/packages/$N" ] && mkdir -p "$SRC"; }
[ -d "$SRC" ] || { echo "no source $SRC"; exit 1; }
if [ -d "$P/packages/$N" ]; then
	mkdir -p "$SRC/rpm"
	cp -a "$P/packages/$N/." "$SRC/rpm/"
	rm -f "$SRC/rpm/prepare.sh"
	# optional per-package source patching (e.g. Halium 9 adjustments)
	[ -f "$P/packages/$N/prepare.sh" ] && bash "$P/packages/$N/prepare.sh" "$SRC"
fi
"$HOME/sfos/sdks/sfossdk/sdk-chroot" bash -s "$N" "$SRC" "$OUT" "$T" <<'EOF'
set -eu
N=$1 SRC=$2 OUT=$3 T=$4
cd "$SRC"
spec=$(ls rpm/*.spec | head -1)
# mb2 shared output directory: RPMs land in $OUT and are used as build deps of later builds
mb2 -t "$T" --output-dir "$OUT" -s "$spec" build -j"$(nproc)" 2>&1 | tee "$HOME/sfos/mb2-$N.log" | tail -25
# Success = rpmbuild wrote packages. mb2 can still exit non-zero afterwards from
# its post-build test step ("None of the selected test suites ... Nothing to do").
grep -q '^Wrote: ' "$HOME/sfos/mb2-$N.log" || { echo "build of $N produced no RPMs"; exit 1; }
ls -l "$OUT"
EOF
