#!/bin/sh
set -eu
fd --type d --type l --follow --no-ignore --owner $USER \
    --exclude /snapshot --exclude /proc --exclude /sys --exclude /dev --exclude /mnt --exclude /tmp \
    --exclude /usr --exclude /var --exclude /etc --exclude /opt --exclude /run --exclude /boot --exclude /srv \
    --exclude node_modules \
    --base-directory / --absolute-path
