#!/bin/bash
# HADK step: replace the SDK target's mesa-llvmpipe EGL/GLES with our Halium 9
# libhybris build (from ~/sfos/rpms), so packages that need hybris EGL can build.
set -eu
"$HOME/sfos/sdks/sfossdk/sdk-chroot" bash -s <<'EOF'
set -eu
T=SailfishOS-latest-aarch64
cd ~/sfos/rpms
rpms=$(ls libhybris-0*.rpm libhybris-devel-*.rpm libhybris-libEGL-*.rpm libhybris-libGLESv*.rpm \
          libhybris-libhardware-*.rpm libhybris-libsync-*.rpm libhybris-libwayland-egl-*.rpm android-headers-*.rpm)
sb2 -t $T -m sdk-install -R zypper --non-interactive in --force-resolution $rpms
sb2 -t $T -m sdk-install -R rpm -qa | grep -E '^(libhybris|mesa-llvmpipe|android-headers)' | sort
EOF
