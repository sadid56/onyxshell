#!/bin/bash

BIN="$HOME/.config/qs/c_tools/bin/hypr_dropdown"
if [ -x "$BIN" ]; then
    exec "$BIN"
fi

spawned=false
if ! hyprctl clients | grep -q "class: kitty-dropdown"; then
    "$HOME/.config/hypr/scripts/terminal.sh" --class kitty-dropdown -o background_opacity=1.0 -o background_blur=0 &
    spawned=true
    for i in {1..50}; do
        if hyprctl clients | grep -q "class: kitty-dropdown"; then
            break
        fi
        sleep 0.05
    done
    sleep 0.05
fi

hyprctl eval 'hl.config({ decoration = { dim_special = 0.0, blur = { special = false } } })'

if [ "$spawned" = true ]; then
    if ! hyprctl monitors | grep -q "special:dropdown"; then
        hyprctl eval "hl.dispatch(hl.dsp.workspace.toggle_special('dropdown'))"
    fi
else
    hyprctl eval "hl.dispatch(hl.dsp.workspace.toggle_special('dropdown'))"
fi
