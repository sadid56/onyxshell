#!/usr/bin/env bash

SHARED_BASE_PKGS=(
    hyprland
    hypridle
    hyprlock
    hyprpicker
    xdg-desktop-portal-hyprland
    xdg-desktop-portal-gtk
    nautilus
    firefox
    jq
    neovim
    cliphist
    socat
    kitty
    fish
    starship
    fastfetch
    cava
    htop
    wl-clipboard
    brightnessctl
    wireplumber
    pipewire
    libsecret
    grim
    slurp
    wf-recorder
    udisks2
    upower
    power-profiles-daemon
    xdg-utils
    gnome-themes-extra
)

get_distro_packages() {
    local target_distro="${1:-arch}"
    local pkgs=("${SHARED_BASE_PKGS[@]}")

    case "$target_distro" in
        arch)
            # Leave an existing PulseAudio server in place on dual-desktop systems.
            if ! pacman -Q pulseaudio >/dev/null 2>&1; then
                pkgs+=(pipewire-pulse)
            fi
            pkgs+=(
                networkmanager
                awww
                hyprpolkitagent
                hyprshot
                hyprsunset
                quickshell
                matugen
                python
                libnotify
                dex
                satty
                noto-fonts
                noto-fonts-cjk
                noto-fonts-emoji
                ttf-jetbrains-mono-nerd
            )
            ;;
        fedora)
            pkgs+=(
                NetworkManager
                python3
                libnotify
                dex-autostart
                pipewire-pulseaudio
                google-noto-sans-cjk-fonts
                google-noto-color-emoji-fonts
                jetbrains-mono-fonts-all
            )
            ;;
        opensuse)
            pkgs+=(
                NetworkManager
                python3
                libnotify-tools
                dex
                pipewire-pulseaudio
                noto-sans-fonts
                noto-coloremoji-fonts
                jetbrains-mono-fonts
            )
            ;;
    esac

    echo "${pkgs[@]}"
}
