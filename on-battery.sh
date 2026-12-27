#!/bin/sh
set -eu
# Succeed only when the system runs on battery. upowerd answers "b true" or
# "b false"; if it cannot be reached, this fails, and the system stays awake.
busctl get-property org.freedesktop.UPower /org/freedesktop/UPower \
    org.freedesktop.UPower OnBattery 2>/dev/null | grep -qx 'b true'
