#!/bin/bash
# Where does the Sailfish device user (uid 100000, "defaultuser") get created?
# Dumps the image's /usr/lib/systemd and /usr/libexec and greps (read-only).
D=${1:-$(ls -d "$HOME"/sfos/image/sfos-*/ | tail -1)}; D=${D%/}
T=$HOME/sfos/imgpeek; rm -rf "$T"; mkdir -p "$T"
for p in /usr/lib/systemd/system /usr/libexec /usr/sbin /usr/lib/oneshot.d /etc/sysusers.d /usr/lib/sysusers.d /usr/lib/tmpfiles.d; do
	mkdir -p "$T$(dirname $p)"
	/sbin/debugfs -R "rdump $p $T$(dirname $p)" "$D/sailfish.img" 2>/dev/null
done
grep -rlIE 'defaultuser|100000' "$T" 2>/dev/null | head -20
echo "--"
grep -rhIE 'useradd|defaultuser' "$T/usr/lib/systemd" "$T/usr/lib/oneshot.d" "$T/usr/lib/sysusers.d" 2>/dev/null | head -20
