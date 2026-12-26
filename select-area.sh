#!/bin/sh
set -eu

# Let the user drag an area or click a visible window, and print its geometry
# for grim. Exits with an error if the user cancels.

# Workspaces are compared by address because named ones have no id in the
# output of hyprctl. An open special workspace covers the active one.
visible=$(hyprctl -j monitors | jq -c '
    map(if .specialWorkspace.name == "" then .activeWorkspace.address else .specialWorkspace.address end)')

# A fullscreen or maximized window hides the others on its workspace
hyprctl -j clients | jq -r --argjson visible "$visible" '
    map(select(.workspace.address | IN($visible[])))
    | group_by(.workspace.address)[]
    | if any(.[]; .fullscreen > 0) then map(select(.fullscreen > 0)) else . end
    | .[] | "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"' | slurp
