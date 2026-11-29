#!/bin/bash
# Phase 0: install the Sailfish Platform SDK chroot in WSL and create the
# aarch64 build target (HADK "Setting up the SDK"). Official sources only:
# releases.sailfishos.org. Idempotent; logs to ~/sfos/sdk-setup.log.
set -eu
W=$HOME/sfos
SDK=$W/sdks/sfossdk
DL=$W/dl
REL=https://releases.sailfishos.org/sdk
mkdir -p "$DL"
exec > >(tee -a "$W/sdk-setup.log") 2>&1
echo "== $(date -Is)"
sudo -n true || { echo "need passwordless sudo in WSL"; exit 1; }

T=Jolla-latest-SailfishOS_Platform_SDK_Chroot-i486.tar.bz2
if [ ! -f "$DL/$T" ]; then
	curl -fL --retry 3 -o "$DL/$T.part" "$REL/installers/latest/$T"
	mv -f "$DL/$T.part" "$DL/$T"
fi
ls -l "$DL/$T"
if [ ! -x "$SDK/sdk-chroot" ]; then
	sudo mkdir -p "$SDK"
	sudo tar --numeric-owner -p -xjf "$DL/$T" -C "$SDK"
fi
sudo touch "$SDK/.test-write" && sudo rm "$SDK/.test-write"

# Run commands inside the chroot (sdk-chroot needs the SDK path as cwd-independent abs path)
in_sdk() { "$SDK/sdk-chroot" bash -c "$*"; }
in_sdk 'cat /etc/os-release | head -3; sdk-assistant list || true'

if ! in_sdk 'sdk-assistant list' | grep -q 'SailfishOS-latest-aarch64'; then
	in_sdk "sdk-assistant -y create SailfishOS-latest $REL/targets/Sailfish_OS-latest-Sailfish_SDK_Tooling-i486.tar.7z"
	in_sdk "sdk-assistant -y create SailfishOS-latest-aarch64 $REL/targets/Sailfish_OS-latest-Sailfish_SDK_Target-aarch64.tar.7z"
fi
in_sdk 'sdk-assistant list; sb2 -t SailfishOS-latest-aarch64 uname -m; sb2 -t SailfishOS-latest-aarch64 cat /etc/os-release | grep VERSION='
echo "== done $(date -Is)"
