#!/usr/bin/env bash

set -eu
: "${HYPRLAND_INSTANCE_SIGNATURE:?Hyprland session required}"
export QS_CONFIG_PATH="$HOME/.config/qs"
hyprctl reload
if ! qs ipc call shell reloadShell; then
    exec "$HOME/.config/hypr/scripts/start_qs.sh"
fi
