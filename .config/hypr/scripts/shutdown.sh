#!/bin/bash

hyprctl clients -j 2>/dev/null | jq -r '.[].address' | while read -r addr; do
    [[ $addr =~ ^0x[0-9a-fA-F]+$ ]] || continue
    hyprctl eval "hl.dispatch(hl.dsp.window.close({ window = 'address:$addr' }))"
done

sleep 0.5

systemctl poweroff
