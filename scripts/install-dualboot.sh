#!/bin/bash
# Install Sailfish OS next to Ubuntu Touch on the TB-X606F (run from Git Bash on
# the PC, tablet running UT and reachable with the UT port's tools/ut.sh).
#  1. unpack the rootfs to /userdata/sailfish/rootfs.img (UT's own files on
#     userdata are not touched; the image is sparse, ~1.6 GB of real data)
#  2. reboot to fastboot and flash sfos-boot.img to `recovery`
#     (`boot` keeps Ubuntu Touch). The current recovery is dumped first.
# Boot Sailfish: from UT `sudo systemctl reboot --reboot-argument=recovery`.
# Back to UT: a normal reboot.
# Undo: fastboot flash recovery <backup>, and rm -r /userdata/sailfish from UT.
# Usage: install-dualboot.sh out/<name>.rootfs.tar.gz out/sfos-boot.img
set -euo pipefail
UT=/c/claude/tab_m10_ubuntu_touch
SSH="$UT/tools/ut.sh"
TGZ=${1:?usage: install-dualboot.sh <rootfs.tar.gz> <sfos-boot.img>}
BOOT=${2:?usage: install-dualboot.sh <rootfs.tar.gz> <sfos-boot.img>}
export PATH="$PATH:/c/Users/me/AppData/Local/Microsoft/WinGet/Packages/Google.PlatformTools_Microsoft.Winget.Source_8wekyb3d8bbwe/platform-tools"

need_mb=3072   # 1.6 GB image data + room for the first boot's writes
free_mb=$(( $("$SSH" "df -k --output=avail /userdata | tail -1" | tr -d ' ') / 1024 ))
echo "userdata free: $free_mb MB, need: $need_mb MB"
[ "$free_mb" -gt "$need_mb" ] || { echo "not enough space on userdata"; exit 1; }

BK=$UT/backup-pre-install/recovery-before-sfos.img
if [ ! -s "$BK" ]; then
	echo "== backup current recovery -> $BK"
	"$SSH" "sudo -n dd if=/dev/disk/by-partlabel/recovery bs=1M status=none" > "$BK"
	ls -l "$BK"
fi

echo "== unpack rootfs to /userdata/sailfish/rootfs.img"
"$SSH" "sudo -n mkdir -p /userdata/sailfish"
"$SSH" "sudo -n tar -C /userdata/sailfish -xzSf - && sudo -n mv -f /userdata/sailfish/sailfish.img /userdata/sailfish/rootfs.img && ls -ls /userdata/sailfish && df -h /userdata" < "$TGZ"

echo "== flash recovery"
"$SSH" "sudo -n systemctl reboot --reboot-argument=bootloader" || true
fastboot flash recovery "$BOOT"   # waits for the device itself
fastboot reboot
echo "done: Ubuntu Touch boots as before; 'sudo systemctl reboot --reboot-argument=recovery' from UT starts Sailfish OS"
