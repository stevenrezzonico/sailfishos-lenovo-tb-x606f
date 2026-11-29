#!/bin/bash
# Which sailfishos/droidmedia release matches the Halium 9 image's libdroidmedia?
# Compares the library's exported droid_media_* symbols with the functions each
# tag's public headers declare. A tag matches when every declared function is
# exported (the library may be newer than the tag, never older).
set -eu
H=$HOME/sfos/halium9
S=$HOME/sfos/src/droidmedia
IMG=$HOME/sfos/src/halium-android-rootfs/android-rootfs.img
mkdir -p "$H"
/sbin/debugfs -R "dump /system/lib64/libdroidmedia.so $H/libdroidmedia.so" "$IMG" 2>/dev/null
nm -D --defined-only "$H/libdroidmedia.so" | awk '{print $3}' | grep '^droid_media' | sort -u > "$H/droidmedia.syms"
echo "library exports $(wc -l < "$H/droidmedia.syms") droid_media_* symbols"
[ -d "$S/.git" ] || git clone -q https://github.com/sailfishos/droidmedia "$S"
git -C "$S" fetch -q --tags
best=
for t in $(git -C "$S" tag --sort=creatordate); do
	decl=$(git -C "$S" show "$t:droidmedia.h" "$t:droidmediacamera.h" "$t:droidmediacodec.h" "$t:droidmediaconstants.h" 2>/dev/null |
		grep -oE '\bdroid_media_[a-z0-9_]+ *\(' | tr -d ' (' | sort -u)
	[ -n "$decl" ] || continue
	missing=$(comm -23 <(echo "$decl") "$H/droidmedia.syms" | wc -l)
	printf '%-22s %s  declared=%-3s missing=%s\n' "$t" "$(git -C "$S" log -1 --format=%cs "$t")" "$(echo "$decl" | wc -l)" "$missing"
	[ "$missing" = 0 ] && best=$t
done
echo "newest fully matching tag: ${best:-none}"
for t in ${SHOW_MISSING:-}; do
	echo "== missing in library for $t:"
	git -C "$S" show "$t:droidmedia.h" "$t:droidmediacamera.h" "$t:droidmediacodec.h" "$t:droidmediaconstants.h" 2>/dev/null |
		grep -oE '\bdroid_media_[a-z0-9_]+ *\(' | tr -d ' (' | sort -u | comm -23 - "$H/droidmedia.syms"
done
