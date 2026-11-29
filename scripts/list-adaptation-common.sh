#!/bin/bash
# List package names in the target's adaptation-common repo (Jolla's device-agnostic HW packages).
"$HOME/sfos/sdks/sfossdk/sdk-chroot" bash -s <<'EOF' 2>/dev/null
sb2 -t SailfishOS-latest-aarch64 -m sdk-install -R zypper --non-interactive se -r adaptation-common -t package '*' \
  | awk -F'|' 'NR>2 {gsub(/ /,"",$2); print $2}' | grep -vE 'debug(info|source)$|-devel$|-tests?$' | sort -u | column -c 200
EOF
