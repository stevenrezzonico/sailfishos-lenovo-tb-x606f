#!/bin/sh
# Create the USB gadget usb-moded drives (we do not use droid-boot's init
# script). RNDIS rather than EEM: Windows binds RNDIS without a driver, which
# is how the PC reaches the tablet for development (developer mode, SSH).
# Template: HelloVolla/droid-config-halium-mimameid setup-configfs.sh.
USB_FUNCTIONS="rndis mtp"
G=/sys/kernel/config/usb_gadget/g1

write() { echo -n "$2" > "$1"; }

[ -d "$G" ] && exit 0
mkdir -p "$G/strings/0x409" "$G/configs/b.1/strings/0x409"
write "$G/idVendor"  "0x18D1"
write "$G/idProduct" "0xD001"
write "$G/strings/0x409/serialnumber" "$(cat /proc/sys/kernel/random/boot_id | cut -c1-8)"
write "$G/strings/0x409/manufacturer" "Lenovo"
write "$G/strings/0x409/product"      "Tab M10 (Sailfish OS)"
write "$G/configs/b.1/strings/0x409/configuration" "$USB_FUNCTIONS"

mkdir "$G/functions/rndis.usb0"
mkdir "$G/functions/ffs.mtp"
ln -s "$G/functions/rndis.usb0" "$G/configs/b.1"
ln -s "$G/functions/ffs.mtp" "$G/configs/b.1"

echo "" > "$G/UDC" 2>/dev/null
ls /sys/class/udc | grep -v dummy | head -n 1 > "$G/UDC"
exit 0
