#!/bin/bash
# Phase 0: prove the aarch64 scratchbox2 target compiles and runs (qemu) a program.
"$HOME/sfos/sdks/sfossdk/sdk-chroot" bash -s <<'EOF'
set -e
mkdir -p ~/sfos/sb2test && cd ~/sfos/sb2test   # sb2 maps /tmp per target; use $HOME
printf 'int main(){return 0;}\n' > h.c
sb2 -t SailfishOS-latest-aarch64 gcc h.c -o h
file h
sb2 -t SailfishOS-latest-aarch64 ./h && echo RUN-OK
EOF
