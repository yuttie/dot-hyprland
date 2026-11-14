#!/bin/sh
set -eu
# Ask upowerd whether the system runs on battery. It answers "b true" or
# "b false"; if upowerd cannot be reached, stay awake.
if busctl get-property org.freedesktop.UPower /org/freedesktop/UPower \
        org.freedesktop.UPower OnBattery 2>/dev/null | grep -qx 'b true'; then
    systemctl suspend-then-hibernate
fi
