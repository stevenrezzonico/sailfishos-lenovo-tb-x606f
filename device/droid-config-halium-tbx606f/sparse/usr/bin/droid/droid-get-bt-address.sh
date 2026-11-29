#!/bin/sh
# Bluetooth address for bluebinder_post.sh (/var/lib/bluetooth/board-address).
# Template: HelloVolla/droid-config-halium-mimameid (reads MTK NVRAM BT_Addr).
# On the TB-X606F the NVRAM record holds MediaTek's placeholder
# 00:00:46:00:00:01, so fall back to a stable per-device address derived from
# the Wi-Fi MAC (last byte + 1, the usual layout on MTK combo chips).

while [ "$(/usr/bin/getprop vendor.service.nvram_init)" != "Ready" ]; do
    sleep 1
done

mkdir -p /var/lib/bluetooth
for f in /mnt/vendor/nvdata/APCFG/APRDEB/BT_Addr /vendor/nvdata/APCFG/APRDEB/BT_Addr; do
    [ -f "$f" ] && addr=$(hexdump -s 0 -n 6 -ve '/1 "%02X:"' "$f" | sed 's/:$//') && break
done

case "$addr" in
""|00:00:46:00:00:01|00:00:00:00:00:00|FF:FF:FF:FF:FF:FF)
    mac=$(cat /sys/class/net/wlan0/address 2>/dev/null)
    [ -n "$mac" ] || exit 0   # bluebinder_post.sh reports the failure
    last=$(( (0x${mac##*:} + 1) % 256 ))
    addr=$(printf '%s:%02X' "$(echo "${mac%:*}" | tr a-f A-F)" "$last")
    ;;
esac
echo "$addr" > /var/lib/bluetooth/board-address
