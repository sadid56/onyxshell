#!/usr/bin/env bash

set -euo pipefail

config="$HOME/.config/hypr/onyx/matugen/config.toml"
wallpaper="$HOME/.config/qs/current_wallpaper"
mode=$1

if [[ $mode != initial ]]; then
    : "${HYPRLAND_INSTANCE_SIGNATURE:?Hyprland session required}"
    exec 9>"${XDG_RUNTIME_DIR:?}/hypr/$HYPRLAND_INSTANCE_SIGNATURE/onyx-palette.lock"
    flock 9
fi

case "$mode" in
    wallpaper)
        image=$2
        shift 2
        awww img "$image" "$@"
        printf '%s\n' "$image" > "$wallpaper"
        ;;
    initial|auto) image=$(cat "$wallpaper") ;;
    color) args=(color hex "$2") ;;
    *) exit 2 ;;
esac

if [[ $mode != color ]]; then
    if [[ ! -f $image ]]; then
        echo "Wallpaper missing: $image" >&2
        exit 1
    fi

    args=(image "$image" --source-color-index 0)
fi

matugen "${args[@]}" --config "$config" -t scheme-content -m dark

if [[ $mode != initial ]]; then
    hyprctl reload
fi
