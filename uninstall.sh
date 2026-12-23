#!/usr/bin/env bash

set -eo pipefail
umask 077

case "${1:-}" in
    -h|--help)
        echo "Usage: ./uninstall.sh [--dry-run]"
        echo "Select configs to archive and installed Arch, Fedora or openSUSE packages to remove. Enter skips a menu."
        exit 0
        ;;
    ''|--dry-run) ;;
    *)
        echo "Unknown option. Try --help." >&2
        exit 2
        ;;
esac

die() {
    echo "$*" >&2
    exit 1
}

(( $# <= 1 )) || die "Too many arguments."
(( EUID != 0 )) || die "Run as your desktop user without sudo."
[[ $HOME == /* && $HOME != / && -d $HOME ]] || die "Invalid home directory."
[[ -z ${HYPRLAND_INSTANCE_SIGNATURE:-} && ${XDG_CURRENT_DESKTOP:-} != *[Hh]yprland* ]] ||
    die "Log out of Hyprland and run from Plasma or a TTY."

root=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)
config="$HOME/.config"
backup=""

report_archive() {
    if [[ -n $backup ]]; then
        printf "Config archive: %q\n" "$backup"
    fi
}

trap report_archive EXIT

# Check every component so a parent symlink cannot redirect a move.
safe_path() {
    local rest=$1 path=$config
    [[ ! -L $path ]] || return 1
    while :; do
        path="$path/${rest%%/*}"
        [[ ! -L $path && -e $path ]] || return 1
        [[ $rest == */* ]] || break
        rest=${rest#*/}
    done
}

recognized() {
    safe_path "$1" || return 1
    case "$1" in
        hypr) [[ -f $config/hypr/hyprland.lua && -f $config/hypr/scripts/start_qs.sh ]] ;;
        qs) [[ -f $config/qs/shell.qml && -f $config/qs/core/IpcService.qml ]] ;;
        hypr/onyx/*) [[ -f $config/hypr/scripts/terminal.sh ]] ;;
        *) [[ -f $config/$1 ]] && cmp -s "$config/$1" "$root/.config/$1" ;;
    esac
}

choose() {
    local line n entry
    local options=("$@")
    chosen=()

    if (( ! ${#options[@]} )); then
        echo "  No eligible items."
        return
    fi

    for ((n = 0; n < ${#options[@]}; n++)); do
        printf '  %2d) %s\n' "$((n+1))" "${options[n]}"
    done

    while :; do
        printf 'Numbers separated by spaces (Enter skips, q cancels): '
        IFS= read -r line || exit 1
        [[ $line != q ]] || exit 0

        chosen=()
        for n in $line; do
            if [[ ! $n =~ ^[1-9][0-9]?$ ]] || (( n > ${#options[@]} )); then
                echo "Invalid choice. Re-enter this menu."
                continue 2
            fi

            entry=${options[n-1]}
            if [[ " ${chosen[*]} " != *" $entry "* ]]; then
                chosen+=("$entry")
            fi
        done
        return 0
    done
}

set -f

echo "Configs under $config (whole directories include personal edits and all children)."
echo "Selecting hypr includes every hypr/onyx item. Partial removal can break shortcuts or themes."

available=()
for item in hypr qs hypr/onyx/{kitty,fish,fastfetch,matugen,starship.toml} \
            xdg-desktop-portal/hyprland-portals.conf; do
    if recognized "$item"; then
        available+=("$item")
    elif [[ -e $config/$item || -L $config/$item ]]; then
        echo "  Skipping unrecognized, modified or linked path: $item"
    fi
done

choose "${available[@]}"

configs=()
for item in "${chosen[@]}"; do
    if [[ $item == hypr/* && " ${chosen[*]} " == *" hypr "* ]]; then
        continue
    fi
    configs+=("$item")
done

source "$root/setup/detect.sh"
detect_distro
case "$DISTRO_FAMILY" in
    arch) backend=pacman ;;
    fedora|opensuse) backend=rpm ;;
    *) backend="" ;;
esac

installed() {
    case "$backend" in
        pacman) [[ $(pacman -Qq "$1" 2>/dev/null) == "$1" ]] ;;
        rpm) [[ $(rpm -q --qf '%{NAME}\n' "$1" 2>/dev/null) == "$1" ]] ;;
    esac
}

echo "Installed packages for $DISTRO_NAME (possibly pre-existing or shared with KDE)."
echo "Keep anything you use elsewhere. Login shells, core services, build tools and fonts are excluded."

available=()
if [[ -n $backend ]] && command -v "$backend" >/dev/null; then
    # Deliberate allowlist, independent of future installer dependencies.
    for pkg in hyprland hypridle hyprlock hyprpicker hyprpolkitagent hyprshot hyprsunset \
               xdg-desktop-portal-hyprland quickshell matugen awww cliphist grim slurp \
               satty wf-recorder gpu-screen-recorder dex dex-autostart wl-clipboard kitty starship fastfetch \
               cava htop nautilus firefox; do
        if installed "$pkg"; then
            available+=("$pkg")
        fi
    done
else
    echo "No supported system package backend detected. Config archiving is still available."
fi

if [[ $backend == rpm ]] && command -v cargo >/dev/null &&
    cargo install --list 2>/dev/null | grep '^matugen v[0-9]' >/dev/null; then
    available+=("cargo:matugen")
fi

choose "${available[@]}"

packages=()
cargo_matugen=0
for item in "${chosen[@]}"; do
    if [[ $item == cargo:matugen ]]; then
        cargo_matugen=1
    else
        packages+=("$item")
    fi
done

if (( ! ${#configs[@]} && ! ${#chosen[@]} )); then
    echo "Nothing selected."
    exit 0
fi

echo "Review your plan"

if (( ${#configs[@]} )); then
    for item in "${configs[@]}"; do
        printf '  Archive %q\n' "$config/$item"
    done
    echo "  Destination: $config/onyxshell_uninstall_<unique-id>/"
fi

if (( ${#packages[@]} )); then
    echo "  System-wide removal via $backend"
    printf '  Remove package %s\n' "${packages[@]}"
    case "$backend" in
        pacman) pacman -R --print --print-format '%n' "${packages[@]}" >/dev/null ;;
        # RPM checks dependencies without scheduling other packages for removal.
        rpm) rpm -e --test "${packages[@]}" ;;
    esac || die "Package preview failed. Nothing changed."
fi

if (( cargo_matugen )); then
    echo "  Remove Matugen from your user Cargo installation."
fi

if [[ ${1:-} == --dry-run ]]; then
    echo "Dry run complete. Nothing changed."
    exit 0
fi

printf 'Type UNINSTALL to proceed, anything else cancels: '
IFS= read -r answer || exit 1
if [[ $answer != UNINSTALL ]]; then
    echo "Cancelled."
    exit 0
fi

for item in "${configs[@]}"; do
    recognized "$item" || die "Config changed. Stopping."
done

if (( ${#configs[@]} )); then
    backup=$(mktemp -d "$config/onyxshell_uninstall_XXXXXXXX")
    for item in "${configs[@]}"; do
        mkdir -p "$(dirname "$backup/$item")"
        mv "$config/$item" "$backup/$item"
        echo "Archived $item"
    done
fi

if (( ${#packages[@]} )); then
    echo "If removal fails, any archived configs stay in the archive."
    case "$backend" in
        pacman) sudo pacman -R "${packages[@]}" ;;
        rpm) sudo rpm -e "${packages[@]}" ;;
    esac || die "Package removal cancelled or failed."
fi

if (( cargo_matugen )); then
    cargo uninstall matugen || die "Cargo removal failed. Previous steps are unchanged."
fi

echo "Finished."
