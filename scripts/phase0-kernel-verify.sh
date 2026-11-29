#!/bin/bash
# Phase 0: apply kernel/sfos.fragment on top of the UT kernel config (olddefconfig
# in a scratch output dir, no build) and rerun mer_verify_kernel_config.
set -eu
SRC=/home/pmos/ut/ci-build/kernel
KO=$HOME/sfos/kernel-cfg
FRAG=/mnt/c/claude/tab_m10_sailfish/kernel/sfos.fragment
[ -f "$SRC/Makefile" ] || { echo "no kernel source at $SRC"; exit 1; }
mkdir -p "$KO"
cp /mnt/c/claude/tab_m10_ubuntu_touch/kernel/config-built "$KO/.config"
grep -E '^(# )?CONFIG_' "$FRAG" | while read -r line; do
	case "$line" in
	"# CONFIG_"*" is not set") k=${line#\# CONFIG_}; "$SRC/scripts/config" --file "$KO/.config" --disable "${k% is not set}" ;;
	CONFIG_*=y) k=${line%%=*}; "$SRC/scripts/config" --file "$KO/.config" --enable "${k#CONFIG_}" ;;
	esac
done
# olddefconfig only needs host tools; gcc from Debian is enough for Kconfig
make -s -C "$SRC" O="$KO" ARCH=arm64 olddefconfig HOSTCFLAGS=-fcommon >/dev/null
echo "== fragment lines not honoured:"
grep -E '^CONFIG_' "$FRAG" | while IFS= read -r line; do grep -qxF "$line" "$KO/.config" || echo "  $line"; done
echo "== checker errors:"
$HOME/sfos/mer-kernel-check/mer_verify_kernel_config "$KO/.config" 2>&1 | grep -A3 '^ERROR' || echo "  none"
cp "$KO/.config" /mnt/c/claude/tab_m10_sailfish/kernel/config-sfos-preview
