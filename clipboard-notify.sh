#!/bin/sh
# Show a notification whenever something is copied to the clipboard, like
# Ghostty's "Copied to clipboard" toast but for every application. Watching
# the clipboard itself also covers copies no application hook sees, such as
# OSC 52 from a terminal.
#
# Run without arguments to start the watcher; wl-paste then re-invokes this
# script with --notify on every clipboard change.
set -eu

if [ "${1-}" != --notify ]; then
    exec wl-paste --watch "$0" --notify
fi

# Emptying the clipboard is not a copy.
case "${CLIPBOARD_STATE-}" in
    nil | clear) exit 0 ;;
esac

# Each copy gets its own notification: replacing the previous one would
# leave the screen unchanged, so a repeated copy would give no feedback.
# For the same reason the x-dedupe hint opts out of the duplicate
# suppression in ~/.config/swaync/dedupe.sh, which would otherwise close
# a copy made within 5 seconds of the previous one.
exec notify-send --app-name Clipboard --icon edit-copy --transient \
    --expire-time 1500 --hint string:x-dedupe:off 'Copied to clipboard'
