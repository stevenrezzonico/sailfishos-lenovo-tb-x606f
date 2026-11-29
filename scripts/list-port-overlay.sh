#!/bin/bash
# List the files of the X606 UT port overlay (pinned input of the UT port), to
# decide which ones the Sailfish device config needs.
tar tzf /home/pmos/ut/inputs/lenovo-x606-3d80035.tar.gz | grep -v '/$' | sed 's|^[^/]*/||' | grep -vE 'recovery.img$' | sort
