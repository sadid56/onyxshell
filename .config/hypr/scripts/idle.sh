#!/usr/bin/env bash
set -eu

if [[ $1 == lock ]]; then
    if [[ -n ${XDG_SESSION_ID:-} ]] && loginctl lock-session "$XDG_SESSION_ID"; then
        exit 0
    fi
    exec hyprlock -c "$HOME/.config/hypr/config/hyprlock.conf"
fi

if [[ $1 == battery ]]; then
    for supply in /sys/class/power_supply/*; do
        if [[ -r $supply/status && $(<"$supply/status") == Discharging ]]; then
            exit 0
        fi
    done
    exit 1
fi

: "${HYPRLAND_INSTANCE_SIGNATURE:?Hyprland session required}"
unit="onyx-idle-$HYPRLAND_INSTANCE_SIGNATURE.service"
config="$HOME/.config/hypr/config/hypridle.conf"
[[ -s $config ]] && command -v hypridle >/dev/null || exit 1

if systemctl --user is-active --quiet "$unit"; then
    if [[ $1 == reload ]]; then
        systemctl --user restart "$unit"
    fi
    exit 0
fi

args=()
for name in WAYLAND_DISPLAY DISPLAY HYPRLAND_INSTANCE_SIGNATURE XDG_SESSION_ID XDG_CURRENT_DESKTOP PATH; do
    if [[ -n ${!name:-} ]]; then
        args+=("--setenv=$name=${!name}")
    fi
done

if ! systemd-run --user --collect --unit="$unit" --service-type=exec \
    --property=Restart=on-failure --property=RestartSec=2 \
    --property="ConditionPathExists=$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket.sock" \
    "${args[@]}" "$(command -v hypridle)" -c "$config"; then
    if [[ $1 == start ]]; then
        exec hypridle -c "$config"
    fi
    exit 1
fi
