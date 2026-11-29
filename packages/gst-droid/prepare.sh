#!/bin/bash
# sailfishos/gst-droid (camera + hardware codecs through droidmedia) at the
# newest release that does not need droidmedia >= 0.20260902.0 (torch API the
# Halium 9 libdroidmedia lacks) and predates the torch work: 0.20251025.0.
set -eu
S=$1
TAG=0.20251025.0
git -C "$S" fetch -q --tags
git -C "$S" checkout -q -f "$TAG"
sed -i "s/^Version: .*/Version:    $TAG/" "$S/rpm/gst-droid.spec"
grep -nE '^Version|droidmedia' "$S/rpm/gst-droid.spec"
