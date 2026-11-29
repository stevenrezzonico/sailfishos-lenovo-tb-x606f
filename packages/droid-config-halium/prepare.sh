#!/bin/bash
# Halium 9 adjustments to sailfishos-open/droid-config-halium (written for
# Halium 11+). Run by scripts/build-pkg.sh on a clean checkout ($1).
set -eu
S=$1
git -C "$S" checkout -q -- . 2>/dev/null || true

# 1. Its vndservicemanager overlay is an Android 11 (API 30) binary linked
#    against a newer libbinder than Halium 9 has; on this tablet the same kind
#    of binary crash-looped every 5 s under Ubuntu Touch. The stock one in the
#    Android 9 vendor partition works, so do not overlay it.
rm -f "$S/sparse/usr/share/halium-overlay/vendor/bin/vndservicemanager"

# 2. libgbinder protocol level for an Android 9 system image.
cat > "$S/sparse/etc/gbinder.conf" <<'EOF'
[General]
ApiLevel = 28
EOF

# 3. wait_for_keymaster polls getprop once a second until a keymaster runs.
#    On the TB-X606F the keymaster HAL is disabled (it needs the Microtrust
#    TEE, which the kernel runs without), so it would poll forever.
rm -f "$S/sparse/usr/lib/systemd/system/wait_for_keymaster.service" \
      "$S/sparse/usr/lib/systemd/system/multi-user.target.wants/wait_for_keymaster.service" \
      "$S/sparse/usr/bin/droid/wait_for_keymaster.sh"

# Release tag so these builds are distinguishable from OBS halium:11 ones.
sed -i 's/^Version:    1$/Version:    1+halium9/' "$S/rpm/droid-config-halium.spec"
grep -n '^Version' "$S/rpm/droid-config-halium.spec"
