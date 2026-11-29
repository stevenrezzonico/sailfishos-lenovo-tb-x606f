#!/bin/bash
# Phase 0: run Sailfish's mer_verify_kernel_config against the UT kernel config.
set -eu
W=$HOME/sfos
mkdir -p "$W"
cd "$W"
[ -d mer-kernel-check ] || git clone -q https://github.com/mer-hybris/mer-kernel-check
cd mer-kernel-check && git pull -q && git log -1 --format='%h %cd' && cd ..
CFG=/mnt/c/claude/tab_m10_ubuntu_touch/kernel/config-built
mer-kernel-check/mer_verify_kernel_config "$CFG" > "$W/kcheck.txt" 2>&1 || true
cat "$W/kcheck.txt"
