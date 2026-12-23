#!/usr/bin/env bash

dir="${XDG_CONFIG_HOME:-$HOME/.config}/autostart"
[[ -d "$dir" ]] || exit 0
command -v dex >/dev/null 2>&1 || exit 0

exec dex -a -s "$dir" -e Hyprland
