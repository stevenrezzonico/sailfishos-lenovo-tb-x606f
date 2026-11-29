#!/bin/bash
# Full build from the documented steps, starting with an empty package repo
# (the previous one is kept as ~/sfos/rpms.old). SDK/target setup
# (phase0-sdk.sh, target-add-repos.sh) is assumed done once.
# Optional: DEBUG_SSH_PUBKEY=<key.pub> for a debug image (see package-image.sh).
set -euo pipefail
D=$(dirname "$0")
rm -rf "$HOME/sfos/rpms.old"
[ -d "$HOME/sfos/rpms" ] && mv "$HOME/sfos/rpms" "$HOME/sfos/rpms.old"
mkdir -p "$HOME/sfos/rpms"
bash "$D/fetch-sources.sh"
bash "$D/prepare-halium-rootfs.sh"
bash "$D/build-boot.sh"          # first: the device config packages the kernel's modules.builtin
bash "$D/build-all.sh"
bash "$D/build-image.sh"
bash "$D/check-image.sh"
