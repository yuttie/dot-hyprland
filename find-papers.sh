#!/bin/sh
set -eu
fd --type f --follow --no-ignore --extension pdf --base-directory ~/Literature
