#!/usr/bin/env bash

# shellcheck disable=SC1091
SCRIPT_DIR_PACKAGES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR_PACKAGES/common.sh"

install_fedora_packages() {
    print_step "Checking and installing Fedora packages..."

    if confirm "Update system repositories with dnf?"; then
        sudo dnf upgrade --refresh -y
    fi

    if ! dnf repolist 2>/dev/null | grep -qi "rpmfusion"; then
        if confirm "Enable RPM Fusion free/nonfree repositories (Recommended for multimedia & fonts)?"; then
            sudo dnf install -y \
                https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm \
                https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm || true
        fi
    fi

    local FEDORA_PKGS
    read -r -a FEDORA_PKGS <<< "$(get_distro_packages "fedora")"

    print_step "Installing repository packages via dnf..."
    sudo dnf install -y --skip-broken "${FEDORA_PKGS[@]}"

    for package in quickshell matugen awww hyprsunset hyprshot hyprpolkitagent; do
        if ! rpm -q "$package" >/dev/null 2>&1; then
            sudo dnf install -y "$package" || print_warn "Could not install $package"
        fi
    done

    print_step "Checking for Quickshell & Matugen on Fedora..."
    if ! command -v qs &>/dev/null; then
        print_info "Quickshell can be installed via COPR or prebuilt binaries on Fedora."
    fi
    if ! command -v matugen &>/dev/null && command -v cargo &>/dev/null; then
        if confirm "Install matugen using cargo?"; then
            cargo install matugen || true
        fi
    fi

    print_success "Fedora package setup completed!"
}
