#!/bin/bash
# Generate modules.builtin for the Sailfish kernel build (no module build).
# Lets modprobe/systemd-modules-load treat built-in drivers (veth, xt_CHECKSUM
# that Waydroid's modules-load.d asks for) as present: without
# /lib/modules/<release>/modules.builtin, modprobe fails and
# systemd-modules-load.service ends up failed.
# Output: ~/sfos/kbuild/out/kernel/modules.builtin
set -euo pipefail
W=$HOME/sfos/kbuild
SRC=$W/kernel
KO=$W/kernel-out
export PATH=$W/toolchain/gcc/bin:$PATH
export LD_LIBRARY_PATH=/home/pmos/src/lenovo/compat-lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
make -s -C "$SRC" O="$KO" ARCH=arm64 CROSS_COMPILE=aarch64-linux-android- \
	CLANG_TRIPLE=aarch64-linux-gnu- CC="$W/toolchain/clang/bin/clang.real" HOSTCFLAGS=-fcommon modules.builtin
cp "$KO/modules.builtin" "$W/out/kernel/modules.builtin"
wc -l "$W/out/kernel/modules.builtin"
grep -E 'veth|xt_CHECKSUM' "$W/out/kernel/modules.builtin"
