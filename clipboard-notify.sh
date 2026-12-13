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
exec notify-send --app-name Clipboard --icon edit-copy --transient \
    --expire-time 1500 'Copied to clipboard'
