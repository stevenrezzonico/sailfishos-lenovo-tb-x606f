#!/bin/bash
# Switch on the MT6765 connectivity Wi-Fi (driver built into the kernel), as
# the Ubuntu Touch port's device-hacks does: wait for Android's NVRAM daemon,
# then put WMT into station mode.

# Wait for the property system to be up.
while [ ! -e /dev/socket/property_service ]; do sleep 0.1; done

# Wait for nvram to be loaded.
while [ "$(getprop vendor.service.nvram_init)" != "Ready" ]; do sleep 0.2; done
while [ "$(getprop vendor.mtk.nvram.ready)" != "1" ]; do sleep 0.2; done

# enable Wi-Fi adapter in client mode
while [ ! -e /dev/wmtWifi ]; do sleep 0.2; done
echo S > /dev/wmtWifi

setprop wifi.interface wlan0
