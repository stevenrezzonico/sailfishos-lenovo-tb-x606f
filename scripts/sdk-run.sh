#!/bin/bash
# Run a command line inside the Platform SDK chroot (helper for interactive checks).
# Usage: sdk-run.sh '<commands>'
exec "$HOME/sfos/sdks/sfossdk/sdk-chroot" bash -c "$1"
