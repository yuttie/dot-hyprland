#!/bin/sh
# Show a notification whenever something is copied to the clipboard, like
# Ghostty's "Copied to clipboard" toast but for every application. Watching
# the clipboard itself also covers copies no application hook sees, such as
# OSC 52 from a terminal.
#
# Run without arguments to start the watcher; wl-paste then re-invokes this
# script with --notify on every clipboard change.
set -eu

# wl-paste also runs the command as soon as it starts, for whatever the
# clipboard already holds, and that is not a copy. So before turning into
# wl-paste, the watcher leaves a marker named after its PID, and the first
# run, a child of that same process, removes the marker instead of
# notifying.
marker=$XDG_RUNTIME_DIR/clipboard-notify

if [ "${1-}" != --notify ]; then
    : >"$marker.$$"
    exec wl-paste --watch "$0" --notify
fi

if rm "$marker.$PPID" 2>/dev/null; then
    exit 0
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
