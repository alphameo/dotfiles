#!/usr/bin/bash

PICKER=" Pick Wallpaper (waypaper)"
RESET=" Reset Wallpaper"

function execute {
	nohup bash -c "$1" >/dev/null 2>&1 </dev/null &
	exit 0
}

function run {
	INP="$@"
	if [[ $INP == $PICKER ]]; then
		execute "~/.scripts/wallpaper-manager"
	elif [[ $INP == $RESET ]]; then
		execute "~/.scripts/wallpaper-reset"
	else
		echo $PICKER
		echo $RESET
		exit 0
	fi
}

if [[ $1 == "open" ]]; then
	selection=$(~/.scripts/dmenus/wallpaper_manager.sh | ~/.scripts/dmenu -p " 󰸉 ")

	[[ -n "$selection" ]] && run "$selection"
else
	run "$@"
fi
