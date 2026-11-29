#!/bin/bash
# Extract the kickstart our device config generates (ssu-kickstarts package)
# and show its user-creation and post-install steps.
set -eu
R=$(ls -t "$HOME"/sfos/rpms/droid-config-halium-tbx606f-ssu-kickstarts-*.rpm | head -1)
X=$HOME/sfos/genks; rm -rf "$X"; mkdir -p "$X"
"$HOME/sfos/sdks/sfossdk/sdk-chroot" bash -s "$R" "$X" <<'EOF' >/dev/null 2>&1
cd "$2" && rpm2cpio "$1" | cpio -idm --quiet
EOF
find "$X" -name '*.ks' | head
K=$(find "$X" -name '*.ks' | grep -i release | head -1)
[ -n "$K" ] || K=$(find "$X" -name '*.ks' | head -1)
echo "== $K"
grep -nE '^(### begin|%post|%pre|%end|repo )|useradd|defaultuser|UID_MIN|oneshot' "$K"
