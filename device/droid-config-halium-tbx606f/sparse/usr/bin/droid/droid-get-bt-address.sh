#!/bin/sh
# Bluetooth address for bluebinder_post.sh (/var/lib/bluetooth/board-address).
# Template: HelloVolla/droid-config-halium-mimameid (reads MTK NVRAM BT_Addr).
# On the TB-X606F the NVRAM record holds MediaTek's placeholder
# 00:00:46:00:00:01, so fall back to a stable per-device address derived from
# the Wi-Fi MAC (last byte + 1, the usual layout on MTK combo chips).
# Runs inside bluebinder.service's sandbox: no /dev/null there, so no
# redirections to it (a failed redirect aborts the command).

while [ "$(/usr/bin/getprop vendor.service.nvram_init)" != "Ready" ]; do
    sleep 1
done

mkdir -p /var/lib/bluetooth
addr=
for f in /mnt/vendor/nvdata/APCFG/APRDEB/BT_Addr /vendor/nvdata/APCFG/APRDEB/BT_Addr; do
    if [ -r "$f" ]; then
        addr=$(hexdump -s 0 -n 6 -ve '/1 "%02X:"' "$f" | sed 's/:$//')
        break
    fi
done

case "$addr" in
""|00:00:46:00:00:01|00:00:00:00:00:00|FF:FF:FF:FF:FF:FF)
    # wlan0 appears only once wlan-module-load has powered WMT on (~10-30 s)
    i=0
    while [ ! -r /sys/class/net/wlan0/address ] && [ $i -lt 60 ]; do
        sleep 1; i=$((i + 1))
    done
    [ -r /sys/class/net/wlan0/address ] || exit 0   # bluebinder_post.sh reports it
    mac=$(cat /sys/class/net/wlan0/address)
    last=$(( (0x${mac##*:} + 1) % 256 ))
    addr=$(printf '%s:%02X' "$(echo "${mac%:*}" | tr a-f A-F)" "$last")
    ;;
esac
echo "$addr" > /var/lib/bluetooth/board-address
