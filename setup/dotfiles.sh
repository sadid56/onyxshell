#!/usr/bin/env bash

has_plasma() {
    command -v startplasma-wayland >/dev/null || command -v plasmashell >/dev/null ||
        [[ "${XDG_CURRENT_DESKTOP:-}" == *KDE* || -f "$HOME/.config/kdeglobals" ]]
}

install_dotfiles() {
    local script_dir="$1" config="$HOME/.config" backup_dir item
    local portal=xdg-desktop-portal/hyprland-portals.conf
    local legacy=environment.d/qs.conf
    local private="$config/hypr/onyx"

    if confirm "Back up and replace Hyprland, qs and the Hyprland portal config?"; then
        mkdir -p "$config"
        backup_dir=$(mktemp -d "$config/onyxshell_backup_$(date +%Y%m%d_%H%M%S)_XXXXXX")
        for item in hypr qs "$portal" chrome-flags.conf; do
            if [[ -e "$config/$item" || -L "$config/$item" ]]; then
                mkdir -p "$(dirname "$backup_dir/$item")"
                mv "$config/$item" "$backup_dir/$item"
            fi
        done

        if [[ -f "$config/$legacy" ]]; then
            if cmp -s "$config/$legacy" "$script_dir/setup/legacy-qs.conf"; then
                mkdir -p "$backup_dir/environment.d"
                mv "$config/$legacy" "$backup_dir/$legacy"
            else
                print_warn "Custom $legacy preserved. Check it for user-wide Qt or QS overrides."
            fi
        fi

        print_info "Previous configs saved in $backup_dir"
        cp -R "$script_dir/.config/hypr" "$script_dir/.config/qs" "$config/"
        mkdir -p "$private" "$config/xdg-desktop-portal"
        cp "$script_dir/.config/$portal" "$config/$portal"
        cp "$script_dir/.config/chrome-flags.conf" "$config/chrome-flags.conf"
        for item in kitty fish fastfetch matugen starship.toml; do
            cp -R "$script_dir/.config/$item" "$private/"
        done

        local wallpaper="$config/qs/current_wallpaper"
        if [[ ! -s $wallpaper || ! -f $(cat "$wallpaper" 2>/dev/null) ]]; then
            echo "$HOME/.config/qs/assets/images/default-wallpaper.png" > "$wallpaper"
        fi

        if ! bash "$config/hypr/scripts/palette.sh" initial; then
            print_warn "Matugen failed. Check the output above before changing wallpaper."
        fi

        chmod +x "$HOME/.config/hypr/scripts/"* 2>/dev/null || true
        chmod +x "$HOME/.config/qs/scripts/"* 2>/dev/null || true

        if [ -d "$HOME/.config/qs/c_tools" ]; then
            print_step "Compiling native C performance suite..."
            if ! command -v gcc &>/dev/null || ! command -v make &>/dev/null; then
                print_error "Missing gcc or make; C tools were not compiled. Install them and run: (cd ~/.config/qs/c_tools && make)"
            elif ! (cd "$HOME/.config/qs/c_tools" && make clean && make); then
                print_error "Failed to compile C tools (bar stats, Wi-Fi scan, dropdown, and alt-tab helpers require them). Re-run: (cd ~/.config/qs/c_tools && make)"
            fi
        fi

        print_success "Dotfiles successfully installed!"
    fi
}
