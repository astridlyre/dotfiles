#!/bin/bash
# "q" in aerc's message list: hide the mail pop-up and leave aerc running, so that
# mail alerts keep coming. CTRL+Q or :quit really quits.
read -r class workspace < <(hyprctl activewindow -j | jq -r '"\(.class) \(.workspace.name)"')

if [[ $class != popup-mail ]]; then
	notify-send -e -u low "aerc isn't in its pop-up here" "Use CTRL+Q to quit"
elif [[ $workspace == special:mail ]]; then
	hyprctl dispatch 'hl.dsp.workspace.toggle_special("mail")'
else
	# It was moved to a normal workspace: put it back out of sight
	hyprctl dispatch 'hl.dsp.window.move({ workspace = "special:mail", follow = false })'
fi
