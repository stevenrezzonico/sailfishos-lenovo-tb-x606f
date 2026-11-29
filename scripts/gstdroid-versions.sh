#!/bin/bash
# droidmedia host packaging and the droidmedia version each gst-droid tag needs.
set -eu
S=$HOME/sfos/src
[ -d "$S/gst-droid/.git" ] || git clone -q https://github.com/sailfishos/gst-droid "$S/gst-droid"
git -C "$S/gst-droid" fetch -q --tags
echo "== droidmedia rpm/ at 0.20260403.0:"
git -C "$S/droidmedia" ls-tree --name-only 0.20260403.0 rpm/
echo "== gst-droid tags -> droidmedia requirement:"
for t in $(git -C "$S/gst-droid" tag --sort=-creatordate | head -15); do
	req=$(git -C "$S/gst-droid" show "$t:rpm/gst-droid.spec" 2>/dev/null | grep -m1 -oE 'droidmedia\)? *>= *[0-9.]+' || true)
	printf '%-14s %s  %s\n' "$t" "$(git -C "$S/gst-droid" log -1 --format=%cs "$t")" "${req:-no version requirement}"
done
