#!/usr/bin/env bash

export QS_CONFIG_PATH="${QS_CONFIG_PATH:-$HOME/.config/qs}"
if [ -z "${QT_QPA_PLATFORMTHEME:-}" ]; then
    if [ -f /usr/lib/qt6/plugins/platformthemes/KDEPlasmaPlatformTheme6.so ]; then
        export QT_QPA_PLATFORMTHEME="kde"
    elif command -v qt6ct >/dev/null 2>&1; then
        export QT_QPA_PLATFORMTHEME="qt6ct"
    else
        export QT_QPA_PLATFORMTHEME="generic"
    fi
fi
if [ -z "${QS_ICON_THEME:-}" ] && command -v python3 >/dev/null 2>&1 && [ -f "$QS_CONFIG_PATH/scripts/icon_themes.py" ]; then
    detected_icon_theme="$(python3 "$QS_CONFIG_PATH/scripts/icon_themes.py" current 2>/dev/null || true)"
    if [ -n "$detected_icon_theme" ]; then
        export QS_ICON_THEME="$detected_icon_theme"
    fi
fi

set -e
exec 9>"${XDG_RUNTIME_DIR:?}/hypr/${HYPRLAND_INSTANCE_SIGNATURE:?}/onyxshell_qs_watchdog.lock"
flock -n 9 || exit 0
set +e

crash_times=()
max_crashes=5
window_secs=30

while [[ -S "$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket.sock" ]]; do
    qs 9>&-
    status=$?

    # Clean exit (0) or explicit termination (SIGTERM=143, SIGINT=130)
    if [ "$status" -eq 0 ] || [ "$status" -eq 130 ] || [ "$status" -eq 143 ]; then
        exit 0
    fi

    now=$(date +%s)
    recent=()
    for t in "${crash_times[@]}"; do
        if [ $((now - t)) -lt "$window_secs" ]; then
            recent+=("$t")
        fi
    done
    recent+=("$now")
    crash_times=("${recent[@]}")

    if [ "${#crash_times[@]}" -ge "$max_crashes" ]; then
        notify-send -u critical "Quickshell stopped" \
            "Crashed ${max_crashes} times in ${window_secs}s; not restarting automatically." 2>/dev/null || true
        exit 1
    fi

    sleep 1
done
