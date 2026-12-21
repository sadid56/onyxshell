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
    gnome-themes-extra
    gcc
    make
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
                cliphist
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
                cliphist
                python3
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
                pipewire-pulseaudio
                noto-sans-fonts
                noto-coloremoji-fonts
                jetbrains-mono-fonts
            )
            ;;
    esac

    echo "${pkgs[@]}"
}
