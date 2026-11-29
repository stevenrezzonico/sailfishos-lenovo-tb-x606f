#!/bin/bash
# Phase 0, route C: what does the Halium 9 GSI used by Ubuntu Touch contain that
# Sailfish's droid-hal side needs? Read-only (debugfs on a copy-free image).
IMG=/mnt/c/claude/tab_m10_ubuntu_touch/downloads/halium/android-rootfs.img
ls -l "$IMG"; file "$IMG"
D() { /sbin/debugfs -R "$1" "$IMG" 2>/dev/null; }
D 'cat /system/build.prop' | grep -E 'ro.build.(version.release|display.id|flavor|fingerprint)|ro.halium'
echo "== hybris/sailfish-relevant libs"
for d in /system/lib64 /system/lib /system/bin; do
	D "ls $d" | tr -s ' \n' '\n' | grep -iE 'droidmedia|minimedia|minisf|miniaf|hybris|camera_compat|sensorfw|nfc|libui_compat|libsurfaceflinger|libmedia_compat|gbinder|servicemanager' | sed "s|^|$d/|"
done | sort -u
echo "== init rc"
D 'ls /system/etc/init' | tr -s ' \n' '\n' | grep -E '\.rc$' | head -80 | tr '\n' ' '; echo
