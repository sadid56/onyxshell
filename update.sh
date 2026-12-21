#!/usr/bin/env bash

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$SCRIPT_DIR"

if [ -f "$SCRIPT_DIR/setup/colors.sh" ]; then
    # shellcheck disable=SC1091
    source "$SCRIPT_DIR/setup/colors.sh"
else
    GREEN="\033[1;32m"
    BLUE="\033[1;34m"
    YELLOW="\033[1;33m"
    RED="\033[1;31m"
    CYAN="\033[1;36m"
    RESET="\033[0m"

    print_step() {
        echo -e "${BLUE}[+] $1${RESET}"
    }

    print_success() {
        echo -e "${GREEN}[✔️] $1${RESET}"
    }

    print_warn() {
        echo -e "${YELLOW}[!] $1${RESET}"
    }

    print_error() {
        echo -e "${RED}[✗] $1${RESET}"
    }
fi

config="$HOME/.config"
private="$config/hypr/onyx"
if [[ ! -f "$private/matugen/config.toml" || ! -f "$config/qs/shell.qml" ||
      ! -f "$config/hypr/lua/dropdown.lua" || ! -f "$config/hypr/scripts/toggle_float.py" ||
      ! -f "$config/qs/modules/overview/Overview.qml" || ! -f "$config/qs/modules/overview/OverviewCard.qml" ||
      ! -f "$config/qs/modules/overview/WorkspaceMoveSelector.qml" ||
      ! -f "$config/qs/services/WindowService.qml" || ! -f "$config/qs/services/ShellStateService.qml" ||
      ! -f "$config/qs/components/ui/ActionArea.qml" ||
      ! -f "$config/qs/design/Design.qml" || ! -f "$config/qs/design/qmldir" ||
      ! -f "$config/hypr/scripts/idle.sh" || ! -f "$config/hypr/scripts/suspend.sh" ||
      ! -f "$config/hypr/scripts/clipboard_watch.sh" || ! -f "$config/qs/core/Activation.js" ||
      ! -f "$config/qs/modules/emoji/EmojiPicker.qml" || ! -f "$config/qs/scripts/clipboard.py" ]]; then
    print_error "Current Onyxshell helpers missing. Skipping sync to protect the repository."
    exit 1
fi

# Never import shared desktop settings or generated terminal palettes.
for dir in hypr qs; do
    rsync -av --delete --exclude=/onyx/ --exclude=/c_tools/ --exclude=__pycache__/ \
        --exclude='test_*.qml' --exclude=current_wallpaper --exclude=user_settings.json --exclude=/lua/overrides.lua --exclude=/monitors.local.lua \
        --exclude=/config/hypridle.conf --exclude=/theme/colors.lua --exclude=/colors.json \
        "$config/$dir/" "$REPO_DIR/.config/$dir/"
done
for dir in kitty fish fastfetch matugen; do
    rsync -av --exclude=matugen_colors.fish --exclude=kitty-colors.conf \
        "$private/$dir/" "$REPO_DIR/.config/$dir/"
done
cp "$private/starship.toml" "$REPO_DIR/.config/starship.toml"
portal=xdg-desktop-portal/hyprland-portals.conf
cp "$config/$portal" "$REPO_DIR/.config/$portal"

echo ""
echo -e "${GREEN}✨ Dotfiles synchronization completed successfully!${RESET}"
echo ""
