#!/bin/bash
set -euo pipefail

# Usage: switch-workspace.sh [--here]
#   --here  bring the workspace to the current monitor instead of
#           switching to the monitor it is on
#
# The option sets the mode the menu opens in. Inside the menu, Alt+B
# toggles it.
#
# The menu is a rofi script mode: rofi runs this script again for every
# event, with ROFI_RETV saying what happened and ROFI_DATA carrying the
# mode from the previous run.

toggle() {
    if [ "$1" = true ]; then echo false; else echo true; fi
}

on_off() {
    if [ "$1" = true ]; then echo on; else echo off; fi
}

. "$(dirname "$0")/lib/lua-quote.sh"

if [ -z "${ROFI_RETV:-}" ]; then
    HERE=false
    for arg in "$@"; do
        case "$arg" in
            --here) HERE=true ;;
            *) echo "Usage: $0 [--here]" >&2; exit 2 ;;
        esac
    done
    # While rofi is open, Hyprland refuses to focus a window, and when rofi
    # closes, it focuses the last window on the monitor rofi was on. So the
    # run that rofi makes for the choice only writes down the Lua to run,
    # and this one runs it after rofi has closed.
    CHOICE="$(mktemp)"
    trap 'rm -f "$CHOICE"' EXIT
    export CHOICE
    # The script inherits rofi's environment, so this seeds its first run.
    export ROFI_DATA="$HERE"
    rofi -show switch -modi "switch:$0" \
        -kb-move-word-back Control+Left \
        -kb-custom-1 Alt+b
    # Nothing is written if the menu is cancelled.
    if [ -s "$CHOICE" ]; then
        hyprctl eval "$(cat "$CHOICE")" > /dev/null
    fi
    exit
fi

HERE="$ROFI_DATA"

case "$ROFI_RETV" in
    1|2)
        # Rofi passes on any ROFI_INFO it was started with, so it says
        # nothing about text typed in.
        if [ "$ROFI_RETV" = 1 ]; then
            # A listed workspace comes with its selector.
            TARGET="$ROFI_INFO"
        elif [[ "$1" =~ ^[[:digit:]]+$ ]]; then
            # A number typed in is a numbered workspace; "name:" refuses
            # numbers.
            TARGET="$1"
        else
            # Other text typed in is the address of a named workspace,
            # created if there is none. "name:" keeps it from being read as
            # a selector such as "next".
            TARGET="name:$1"
        fi
        WS="$(lua_quote "$TARGET")"
        # Rofi would show anything printed to it as a new list instead of
        # closing.
        {
            if [ "$HERE" = true ]; then
                # If the workspace is visible on another monitor, focusing
                # it with on_current_monitor swaps it with the one visible
                # here. Moving it here first leaves that one in place. A
                # workspace yet to be created cannot be moved.
                echo "if hl.get_workspace($WS) then hl.dispatch(hl.dsp.workspace.move({ workspace = $WS, monitor = 'current' })) end"
            fi
            echo "hl.dispatch(hl.dsp.focus({ workspace = $WS, on_current_monitor = $HERE }))"
        } > "$CHOICE"
        exit 0
        ;;
    10) HERE="$(toggle "$HERE")" ;;
esac

PROMPT="Switch workspace"
if [ "$HERE" = true ]; then
    PROMPT="Bring workspace here"
fi

printf '\0prompt\x1f%s\n' "$PROMPT"
printf '\0message\x1f%s\n' "<b>Alt+B</b> bring here: $(on_off "$HERE")"
printf '\0data\x1f%s\n' "$HERE"
printf '\0use-hot-keys\x1ftrue\n'
printf '\0keep-filter\x1ftrue\n'
printf '\0keep-selection\x1ftrue\n'
hyprctl -j workspaces | jq -r -L "$(dirname "$0")/lib" 'include "workspace"; rofi_rows'
