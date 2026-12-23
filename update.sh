#!/usr/bin/env bash

set -euo pipefail

DRY_RUN=0
case "${1:-}" in
    -h|--help)
        echo "Usage: ./update.sh [--dry-run]"
        echo "Safely update ~/.config from this repository while preserving personal state and overrides."
        exit 0
        ;;
    --dry-run)
        DRY_RUN=1
        ;;
    "") ;;
    *)
        echo "Unknown option: $1 (try --help)" >&2
        exit 2
        ;;
esac

if ! command -v rsync >/dev/null 2>&1; then
    echo "rsync is required but not installed. Aborting." >&2
    exit 1
fi

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
config="$HOME/.config"
private="$config/hypr/onyx"

if [[ ! -d "$REPO_DIR/.config/hypr" || ! -d "$REPO_DIR/.config/qs" ]]; then
    echo "Repository configs missing. Aborting." >&2
    exit 1
fi

rsync_opts=(-av)
if (( DRY_RUN )); then
    rsync_opts+=(--dry-run)
    echo "Dry run mode — no files will be modified."
else
    mkdir -p "$config/hypr" "$config/qs" "$private" "$config/xdg-desktop-portal"
fi

# Keep personal state, overrides and generated palettes intact.
for dir in hypr qs; do
    rsync "${rsync_opts[@]}" --delete --exclude=/onyx/ --exclude=__pycache__/ \
        --exclude='test_*.qml' --exclude=current_wallpaper --exclude=user_settings.json \
        --exclude=/lua/overrides.lua --exclude=/monitors.local.lua \
        --exclude=/config/hypridle.conf --exclude=/theme/colors.lua \
        --exclude=/theme/hyprlock-colors.conf --exclude=/colors.json \
        "$REPO_DIR/.config/$dir/" "$config/$dir/"
done

for dir in kitty fish fastfetch matugen; do
    if (( ! DRY_RUN )); then
        mkdir -p "$private/$dir"
    fi
    rsync "${rsync_opts[@]}" --exclude=matugen_colors.fish --exclude=kitty-colors.conf \
        "$REPO_DIR/.config/$dir/" "$private/$dir/"
done

if (( DRY_RUN )); then
    echo "Would copy starship.toml -> $private/starship.toml"
    echo "Would copy hyprland-portals.conf -> $config/xdg-desktop-portal/hyprland-portals.conf"
    echo "Dry run complete."
    exit 0
fi

cp "$REPO_DIR/.config/starship.toml" "$private/starship.toml"
cp "$REPO_DIR/.config/xdg-desktop-portal/hyprland-portals.conf" "$config/xdg-desktop-portal/hyprland-portals.conf"

chmod +x "$config/hypr/scripts/"* 2>/dev/null || true
chmod +x "$config/qs/scripts/"* 2>/dev/null || true

if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" && -x "$config/hypr/scripts/reload.sh" ]]; then
    "$config/hypr/scripts/reload.sh"
fi

echo "Applied Onyxshell configs to $config."
