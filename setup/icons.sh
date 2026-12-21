#!/usr/bin/env bash

# shellcheck disable=SC1091

setup_icons() {
    print_step "Checking icon theme..."

    if [ -d "$HOME/.local/share/icons/Colloid-Dark" ] || [ -d "/usr/share/icons/Colloid-Dark" ]; then
        print_success "Colloid icon theme is already installed!"
        return 0
    fi

    print_info "Optional Colloid icons are available at https://github.com/vinceliuice/Colloid-icon-theme"
}
