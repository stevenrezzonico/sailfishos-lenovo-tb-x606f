#!/bin/bash
# Halium 9 fix for mer-hybris/qt5-qpa-hwcomposer-plugin (run by build-pkg.sh on
# a clean checkout, $1).
#
# hwc2: with QPA_HWC_NO_SLOT_CACHE set, always pass the client target buffer.
# When a buffer is already cached in a slot, present() passes a null buffer to
# hwc2_compat_display_set_client_target() and relies on the compat layer to use
# the slot. The Halium 9 libhwc2_compat_layer dereferences the buffer instead:
# lipstick crashed (SIGSEGV in QSGRenderThread) after the first frames on the
# TB-X606F. The device config sets QPA_HWC_NO_SLOT_CACHE=1.
set -eu
S=$1
F=$S/hwcomposer/hwcomposer_backend_v20.cpp
git -C "$S" checkout -q -- hwcomposer/hwcomposer_backend_v20.cpp
sed -i \
    -e 's|^\(\s*\)HWComposerNativeWindowBuffer \*target = buffer;$|&\n\1static const bool noSlotCache = qEnvironmentVariableIsSet("QPA_HWC_NO_SLOT_CACHE");  // tbx606|' \
    -e 's|^\(\s*\)target = nullptr;$|\1if (!noSlotCache)  // tbx606\n\1    target = nullptr;|' \
    "$F"
grep -q 'static const bool noSlotCache' "$F" && grep -q 'if (!noSlotCache)' "$F" || { echo "prepare: patch did not apply"; exit 1; }
grep -n -A3 'noSlotCache' "$F"
