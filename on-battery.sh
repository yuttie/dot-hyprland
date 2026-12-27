#!/bin/sh
set -eu
# Succeed only when the system runs on battery. systemd-ac-power reads the
# state from the kernel and prints "yes" on AC power or "no" on battery; if it
# prints neither, this fails, and the system stays awake.
systemd-ac-power --verbose 2>/dev/null | grep -qx no
