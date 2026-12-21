#!/usr/bin/env bash

export PATH="$HOME/.local/bin:/usr/local/bin:/usr/bin:$PATH"

ACTION="$1"
ARG="$2"
instance="${XDG_RUNTIME_DIR:?}/hypr/${HYPRLAND_INSTANCE_SIGNATURE:?}"
STATE_FILE="$instance/onyx-nightlight.state"
sock="$instance/.hyprsunset.sock"

HYPRSUNSET_BIN="$(which hyprsunset 2>/dev/null || echo "$HOME/.local/bin/hyprsunset")"

ensure_daemon() {
    if ! [ -S "$sock" ]; then
        setsid "$HYPRSUNSET_BIN" -i >/dev/null 2>&1 &
        for i in {1..25}; do
            if [ -S "$sock" ]; then
                break
            fi
            sleep 0.01
        done
    fi
}

case "$ACTION" in
    on)
        VAL="${ARG:-50}"
        TEMP=$(( 6500 - (VAL * 40) ))
        ensure_daemon
        hyprctl hyprsunset temperature "$TEMP" >/dev/null 2>&1
        echo "$VAL" > "$STATE_FILE"
        ;;
    off)
        hyprctl hyprsunset identity >/dev/null 2>&1 || true
        rm -f "$STATE_FILE"
        ;;
    set)
        VAL="${ARG:-50}"
        TEMP=$(( 6500 - (VAL * 40) ))
        ensure_daemon
        hyprctl hyprsunset temperature "$TEMP" >/dev/null 2>&1
        echo "$VAL" > "$STATE_FILE"
        ;;
    status)
        if [ -f "$STATE_FILE" ] && [ -S "$sock" ]; then
            echo "on"
        else
            echo "off"
        fi
        ;;
    get)
        if [ -f "$STATE_FILE" ]; then
            cat "$STATE_FILE"
        else
            echo "50"
        fi
        ;;
    *)
        echo "Usage: $0 {on [0-100]|off|set <0-100>|status|get}"
        ;;
esac
