#!/bin/bash
# Clone/update the upstream sources the Halium 9 Sailfish packages are built from.
# Pinned commits are recorded in sources.lock (written by this script).
set -eu
S=$HOME/sfos/src
mkdir -p "$S"
LOCK=/mnt/c/claude/tab_m10_sailfish/sources.lock
: > "$LOCK.new"
get() { # name url branch
	local d=$S/$1
	if [ ! -d "$d/.git" ]; then
		git clone -q --recurse-submodules -b "$3" "$2" "$d"
	else
		git -C "$d" fetch -q origin "$3" && git -C "$d" checkout -q "origin/$3" 2>/dev/null || true
	fi
	echo "$1 $2 $3 $(git -C "$d" rev-parse HEAD)" >> "$LOCK.new"
}
get android-headers https://github.com/Halium/android-headers halium-9.0
get libhybris https://github.com/mer-hybris/libhybris master
get qt5-qpa-hwcomposer-plugin https://github.com/mer-hybris/qt5-qpa-hwcomposer-plugin master
get pulseaudio-modules-droid-jb2q https://github.com/mer-hybris/pulseaudio-modules-droid-jb2q master
get droid-config-halium https://github.com/sailfishos-open/droid-config-halium main
# camera/codecs; packages/*/prepare.sh check out the release tags that match
# the Halium 9 libdroidmedia
get droidmedia https://github.com/sailfishos/droidmedia master
get gst-droid https://github.com/sailfishos/gst-droid master
# shared droid-config packaging, used as droid-configs-device/ by our device config
get droid-hal-configs https://github.com/mer-hybris/droid-hal-configs master
mv "$LOCK.new" "$LOCK"
cat "$LOCK"
grep -nE '^[a-z]+:|install' "$S/android-headers/Makefile" | head -20
ls "$S/libhybris" "$S/libhybris/rpm"
