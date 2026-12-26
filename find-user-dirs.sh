#!/bin/sh
set -eu
# Directories to leave out on this host only, in .gitignore format
ignore_file=$(dirname "$(realpath "$0")")/host/$(hostname).fdignore
if [ -f "$ignore_file" ]; then
    set -- --ignore-file "$ignore_file"
fi
fd --type d --follow --no-ignore --owner $USER \
    --exclude /snapshot --exclude /proc --exclude /sys --exclude /dev --exclude /mnt --exclude /tmp \
    --exclude /usr --exclude /var --exclude /etc --exclude /opt --exclude /run --exclude /boot --exclude /srv \
    --exclude node_modules --exclude target --exclude '*.lrdata' --exclude morgue \
    "$@" \
    --base-directory / --absolute-path
