#!/bin/bash
# Download aarch64 RPMs (and dependencies) from the target's configured Sailfish
# repositories into ~/sfos/dl-rpms, e.g. debug tools for the tablet.
# Usage: fetch-target-rpms.sh gdb ...
set -eu
T=SailfishOS-latest-aarch64
mkdir -p "$HOME/sfos/dl-rpms"
"$HOME/sfos/sdks/sfossdk/sdk-chroot" bash -s "$T" "$@" <<'EOF'
T=$1; shift
sb2 -t $T -m sdk-install -R zypper --non-interactive download "$@" | tail -3
EOF
find "$HOME/sfos/targets/$T/var/cache/zypp/packages" -name '*.rpm' -newer "$HOME/sfos/dl-rpms" -exec cp {} "$HOME/sfos/dl-rpms/" \; 2>/dev/null || true
find "$HOME/sfos/targets/$T/var/cache/zypp/packages" -name 'gdb*.rpm' -exec cp {} "$HOME/sfos/dl-rpms/" \;
ls -l "$HOME/sfos/dl-rpms"
