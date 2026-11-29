#!/bin/bash
# Diagnose: which repos the aarch64 target has, whether devel deps are found, mb2 options.
"$HOME/sfos/sdks/sfossdk/sdk-chroot" bash -s <<'EOF'
T=SailfishOS-latest-aarch64
sb2 -t $T -m sdk-install -R zypper lr -u
sb2 -t $T -m sdk-install -R zypper --non-interactive ref >/dev/null 2>&1
sb2 -t $T -m sdk-install -R zypper se -s wayland-devel vulkan-headers android-headers | tail -8
mb2 --help 2>&1 | grep -iE 'snapshot|search|output' | head -12
sdk-assistant list
EOF
