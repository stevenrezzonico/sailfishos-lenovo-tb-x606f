#!/bin/bash
# sf.sh 'CMD' : run CMD as root on the tablet's Sailfish OS over USB (developer
# mode network 192.168.2.15). Debug access only: the key is the UT port's
# bring-up key, installed by hand into /root/.ssh of the local rootfs image.
ssh -i /c/claude/tab_m10_ubuntu_touch/keys/ut_ed25519 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
    -o LogLevel=ERROR -o ConnectTimeout=8 root@${SF_HOST:-192.168.2.15} "$1"
