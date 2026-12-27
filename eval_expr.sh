#!/bin/bash
set -euo pipefail

# Print the value of a Python expression, or the error that it raises. Names
# from math need no prefix. pow is the built-in one, which keeps integers exact
evaluate() {
    python - "$1" << 'EOF'
import math, sys
from math import *
from builtins import pow

try:
    print(eval(sys.argv[1]))
except Exception as error:
    print(f"{type(error).__name__}: {error}")
    sys.exit(1)
EOF
}

# Notifications read their body as markup
escape() {
    sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g' <<< "$1"
}

expr=$(rofi -dmenu -p 'Python Expression' -l 0 < /dev/null)
[ -n "$expr" ] || exit 0
if ! result=$(evaluate "$expr"); then
    notify-send --icon="calculator" -- "Evaluation Error" "$(escape "$result")"
    exit 1
fi
action=$(notify-send --icon="calculator" --action="copy=Copy" -- "Evaluation Result" "$(escape "$result")")
case "$action" in
    "copy")
        echo -n "$result" | wl-copy
        ;;
esac
