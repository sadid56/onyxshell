#!/usr/bin/env bash

# shellcheck disable=SC1091
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$SCRIPT_DIR/setup/colors.sh"
source "$SCRIPT_DIR/setup/detect.sh"
source "$SCRIPT_DIR/setup/packages/arch.sh"
source "$SCRIPT_DIR/setup/packages/fedora.sh"
source "$SCRIPT_DIR/setup/packages/opensuse.sh"
source "$SCRIPT_DIR/setup/dotfiles.sh"
source "$SCRIPT_DIR/setup/display_manager.sh"
source "$SCRIPT_DIR/setup/shell.sh"
source "$SCRIPT_DIR/setup/icons.sh"

show_help() {
    echo "Usage: ./install.sh [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -y, --yes      Automatic yes to all prompts (non-interactive mode)"
    echo "  -h, --help     Show this help message and exit"
    echo ""
    echo "Supported Distributions:"
    echo "  - Arch Linux & Arch-based derivatives (EndeavourOS, Manjaro, CachyOS, etc.)"
    echo "  - Fedora & Fedora-based derivatives"
    echo "  - openSUSE (Tumbleweed & Leap)"
    echo ""
}

for arg in "$@"; do
    case "$arg" in
        -h|--help)
            show_help
            exit 0
            ;;
    esac
done

init_flags "$@"

validate_supported_distro

print_banner "$DISTRO_NAME"

case "$DISTRO_FAMILY" in
    arch)
        install_arch_packages
        ;;
    fedora)
        install_fedora_packages
        ;;
    opensuse)
        install_opensuse_packages
        ;;
    *)
        print_warn "Skipping automatic package installation for unrecognized distribution."
        ;;
esac

install_dotfiles "$SCRIPT_DIR"

if has_plasma; then
    print_info "Plasma detected. Keeping display manager, login shell and icon themes unchanged."
else
    setup_display_manager
    setup_user_shell
    setup_icons
fi

echo ""
echo -e "${GREEN}${BOLD}====================================================${RESET}"
echo -e "${GREEN}${BOLD}      🎉   Onyxshell Installation Complete!  🎉${RESET}"
echo -e "${GREEN}${BOLD}====================================================${RESET}"
echo -e "${CYAN}Wallpapers (manual):${RESET} Put your wallpapers in ~/Pictures/wallpapers"
echo -e "${CYAN}Reboot your system or start Hyprland to enjoy Onyxshell!${RESET}"
echo ""
