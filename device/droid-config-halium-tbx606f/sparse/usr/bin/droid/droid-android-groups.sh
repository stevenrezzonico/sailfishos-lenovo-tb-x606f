#!/bin/sh
# Create the Android groups (AIDs) that Sailfish services and device nodes use.
# droid-config-halium ships the list (droid.ids, installed under /usr/lib64/droid
# by its spec) but nothing in the Halium packaging creates the groups. Missing
# groups broke bluetoothd (SupplementaryGroups=uhid -> status 216/GROUP).
# Existing group names and used GIDs are left alone. Runs every boot (cheap).
IDS=
for f in /usr/lib/droid/droid.ids /usr/lib64/droid/droid.ids; do
    [ -f "$f" ] && IDS=$f && break
done

{
    [ -n "$IDS" ] && cat "$IDS"
    # Not in droid.ids but used by Sailfish units (bluetooth.service.d/uhid.conf)
    echo "uhid 3011"
} | while read -r name gid; do
    [ -n "$name" ] && [ -n "$gid" ] || continue
    getent group "$name" >/dev/null && continue
    getent group "$gid" >/dev/null && { echo "gid $gid in use, not creating $name"; continue; }
    groupadd -r -g "$gid" "$name" && echo "created group $name ($gid)"
done
exit 0
