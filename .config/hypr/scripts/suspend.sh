#!/usr/bin/env bash
set -euo pipefail

if ! command -v systemctl >/dev/null 2>&1; then
    notify-send -u critical "Suspend Unavailable" "systemctl is not available on this system." 2>/dev/null || true
    exit 1
fi

if [[ "$(systemctl can-suspend 2>/dev/null || true)" == "no" ]]; then
    notify-send -u normal "Suspend Unavailable" "System suspend is disabled or unsupported." 2>/dev/null || true
    exit 1
fi

# Lock via loginctl so hypridle's lock_cmd (pidof hyprlock || hyprlock ...) avoids duplicate lock processes.
if command -v loginctl >/dev/null 2>&1; then
    loginctl lock-session 2>/dev/null || true
    sleep 0.25
fi

if ! systemctl suspend; then
    notify-send -u critical "Suspend Failed" "Unable to suspend the system." 2>/dev/null || true
    exit 1
fi
