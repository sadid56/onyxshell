#!/usr/bin/env bash
set -euo pipefail

ACTION="${1:-status}"
RUNTIME_BASE="${XDG_RUNTIME_DIR:-/tmp}"
if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
    STATE_DIR="$RUNTIME_BASE/hypr/$HYPRLAND_INSTANCE_SIGNATURE"
else
    STATE_DIR="$RUNTIME_BASE/onyxshell"
fi

mkdir -p -m 700 "$STATE_DIR"
PID_FILE="$STATE_DIR/onyx-clip-watch.pids"
SENSITIVE_FLAG="$STATE_DIR/onyx-clipboard-sensitive"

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
    if [[ -f "$SENSITIVE_FLAG" ]]; then
        return 0
    fi
    if watchers_running; then
        return 0
    fi
    stop_owned_watchers
    command -v wl-paste >/dev/null 2>&1 || exit 0
    command -v cliphist >/dev/null 2>&1 || exit 0

    # Skip the initial trigger on resume so clipboard contents copied during sensitive mode are not stored.
    if [[ "${2:-}" == "--skip-initial" ]]; then
        wl-paste --type text --watch sh -c 'if [ ! -f "$1" ]; then touch "$1"; exit 0; fi; exec cliphist store' _ "$STATE_DIR/.clip-skip-text" >/dev/null 2>&1 &
        local p1=$!
        wl-paste --type image --watch sh -c 'if [ ! -f "$1" ]; then touch "$1"; exit 0; fi; exec cliphist store' _ "$STATE_DIR/.clip-skip-img" >/dev/null 2>&1 &
        local p2=$!
        printf '%s\n%s\n' "$p1" "$p2" > "$PID_FILE"
    else
        wl-paste --type text --watch cliphist store >/dev/null 2>&1 &
        local p1=$!
        wl-paste --type image --watch cliphist store >/dev/null 2>&1 &
        local p2=$!
        printf '%s\n%s\n' "$p1" "$p2" > "$PID_FILE"
    fi
}

case "$ACTION" in
    start)
        rm -f "$STATE_DIR/.clip-skip-text" "$STATE_DIR/.clip-skip-img"
        start_watchers
        ;;
    pause|sensitive-on)
        : > "$SENSITIVE_FLAG"
        stop_owned_watchers
        rm -f "$STATE_DIR/.clip-skip-text" "$STATE_DIR/.clip-skip-img"
        ;;
    resume|sensitive-off)
        rm -f "$SENSITIVE_FLAG" "$STATE_DIR/.clip-skip-text" "$STATE_DIR/.clip-skip-img"
        start_watchers "" --skip-initial
        ;;
    status)
        if [[ -f "$SENSITIVE_FLAG" ]]; then
            echo "sensitive"
        else
            echo "active"
        fi
        ;;
    *)
        echo "Usage: $0 {start|pause|resume|status}" >&2
        exit 2
        ;;
esac
