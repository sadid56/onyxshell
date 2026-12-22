#!/usr/bin/env bash
set -euo pipefail

ACTION="${1:-start}"
RUNTIME_BASE="${XDG_RUNTIME_DIR:-/tmp}"
if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
    STATE_DIR="$RUNTIME_BASE/hypr/$HYPRLAND_INSTANCE_SIGNATURE"
else
    STATE_DIR="$RUNTIME_BASE/onyxshell"
fi

mkdir -p -m 700 "$STATE_DIR"
PID_FILE="$STATE_DIR/onyx-clip-watch.pids"

stop_owned_watchers() {
    if [[ ! -f "$PID_FILE" ]]; then
        return 0
    fi
    while IFS= read -r pid; do
        [[ "$pid" =~ ^[0-9]+$ ]] || continue
        if kill -0 "$pid" 2>/dev/null; then
            cmd=$(cat "/proc/$pid/cmdline" 2>/dev/null | tr '\0' ' ' || true)
            if [[ "$cmd" == *wl-paste* || "$cmd" == *cliphist* ]]; then
                kill "$pid" 2>/dev/null || true
            fi
        fi
    done < "$PID_FILE"
    rm -f "$PID_FILE"
}

watchers_running() {
    [[ -f "$PID_FILE" ]] || return 1
    local alive=0
    while IFS= read -r pid; do
        [[ "$pid" =~ ^[0-9]+$ ]] || continue
        if kill -0 "$pid" 2>/dev/null; then
            alive=$((alive + 1))
        fi
    done < "$PID_FILE"
    (( alive > 0 ))
}

start_watchers() {
    if watchers_running; then
        return 0
    fi
    stop_owned_watchers
    command -v wl-paste >/dev/null 2>&1 || exit 0
    command -v cliphist >/dev/null 2>&1 || exit 0

    wl-paste --type text --watch cliphist store >/dev/null 2>&1 &
    local p1=$!
    wl-paste --type image --watch cliphist store >/dev/null 2>&1 &
    local p2=$!
    printf '%s\n%s\n' "$p1" "$p2" > "$PID_FILE"
}

case "$ACTION" in
    start)
        start_watchers
        ;;
    stop)
        stop_owned_watchers
        ;;
    status)
        if watchers_running; then
            echo "active"
        else
            echo "stopped"
        fi
        ;;
    *)
        echo "Usage: $0 {start|stop|status}" >&2
        exit 2
        ;;
esac
