#!/bin/bash
# Add the community hw:common repository (community-adaptation, mce-plugin-libhybris,
# ...) to the aarch64 build target. Idempotent.
set -eu
"$HOME/sfos/sdks/sfossdk/sdk-chroot" bash -s <<'EOF'
set -eu
T=SailfishOS-latest-aarch64
Z="sb2 -t $T -m sdk-install -R zypper --non-interactive"
$Z lr | grep -q hw-common || \
	$Z ar -G https://repo.sailfishos.org/obs/nemo:/devel:/hw:/common/sailfish_latest_aarch64/ hw-common
$Z ref hw-common >/dev/null
# mb2 build snapshots do not see repos added later, but they do see packages
# installed in the base target: preinstall the device-config build deps.
$Z in community-adaptation-devel qt5-qttools-kmap2qmap ssu-kickstart-configuration-jolla | tail -3
sb2 -t $T -m sdk-install -R rpm -q --whatprovides community-adaptation
EOF
