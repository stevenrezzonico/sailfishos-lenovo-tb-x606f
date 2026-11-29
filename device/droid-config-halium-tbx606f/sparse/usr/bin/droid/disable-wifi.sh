#!/bin/bash
# Switch the MT6765 Wi-Fi off again (WMT power-off).
[ -e /dev/wmtWifi ] && echo 0 > /dev/wmtWifi
exit 0
