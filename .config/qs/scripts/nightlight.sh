#!/usr/bin/env bash

export PATH="$HOME/.local/bin:/usr/local/bin:/usr/bin:$PATH"

ACTION="$1"
ARG="${2:-}"
instance="${XDG_RUNTIME_DIR:?}/hypr/${HYPRLAND_INSTANCE_SIGNATURE:?}"
STATE_FILE="$instance/onyx-nightlight.state"
sock="$instance/.hyprsunset.sock"

ensure_daemon() {
    if ! [ -S "$sock" ]; then
        setsid hyprsunset -i >/dev/null 2>&1 &
        for i in {1..25}; do
            if [ -S "$sock" ]; then
                break
            fi
            sleep 0.01
        done
    fi
}

case "$ACTION" in
    on|set)
        VAL="${ARG:-50}"
        [[ $VAL =~ ^([0-9]|[1-9][0-9]|100)$ ]] || exit 2
        TEMP=$(( 6500 - (VAL * 40) ))
        ensure_daemon
        hyprctl hyprsunset temperature "$TEMP" >/dev/null 2>&1 || exit 1
        echo "$VAL" > "$STATE_FILE"
        ;;
    off)
        if [[ -S $sock ]]; then
            hyprctl hyprsunset identity >/dev/null 2>&1 || exit 1
        fi
        rm -f "$STATE_FILE"
        ;;
    read)
        if [[ -S $sock && -f $STATE_FILE ]]; then
            cat "$STATE_FILE"
        else
            echo off
        fi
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
        echo "Usage: $0 {on [0-100]|off|set <0-100>|status|get|read}"
        ;;
esac
