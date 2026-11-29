#!/bin/bash
# Host side of sailfishos/droidmedia (headers + hybris wrapper, no Android build)
# at the release whose API the Halium 9 image's libdroidmedia.so implements:
# scripts/droidmedia-match.sh shows 0.20260403.0 is fully covered (only
# droid_media_init is "missing", and that is defined in the host-side hybris.c).
# Later releases add droid_media_camera_set_torch_mode, which the image lacks.
set -eu
S=$1
TAG=0.20260403.0
git -C "$S" fetch -q --tags
git -C "$S" checkout -q -f "$TAG"
# Only the -devel package: rpm/droidmedia.spec builds the Android side.
rm -f "$S/rpm/droidmedia.spec"
sed -i "s/^Version: .*/Version:       $TAG/" "$S/rpm/droidmedia-devel.spec"
grep -n '^Version' "$S/rpm/droidmedia-devel.spec"
