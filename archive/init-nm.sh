#!/usr/bin/env bash

timestamp=$(date +"%Y%m%d_%H%M%S")

conf="$HOME/.config/manual/etc/NetworkManager/dispatcher.d/90-open_captive_portal"
etc_conf="/etc/NetworkManager/dispatcher.d/90-open_captive_portal"
if [ -e "$etc_conf" ]; then
    if [ -L "$etc_conf" ]; then
        sudo rm "$etc_conf"
    else
        sudo mv "$etc_conf" "${etc_conf}.${timestamp}.bak"
    fi
fi
sudo ln -rs "$conf" "$etc_conf"
