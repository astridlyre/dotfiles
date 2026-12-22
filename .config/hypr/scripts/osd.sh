#!/bin/bash
# usage: osd.sh volume up|down|mute  |  osd.sh brightness up|down
sink=@DEFAULT_AUDIO_SINK@

case "$1-$2" in
volume-up) wpctl set-volume -l 1 "$sink" 5%+ ;;
volume-down) wpctl set-volume "$sink" 5%- ;;
volume-mute) wpctl set-mute "$sink" toggle ;;
brightness-up) brightnessctl -q -n2 set 5%+ ;;
brightness-down) brightnessctl -q -n2 set 5%- ;;
*)
	echo "usage: osd.sh volume up|down|mute | brightness up|down" >&2
	exit 1
	;;
esac

if [ "$1" = volume ]; then
	state=$(wpctl get-volume "$sink")
	value=$(awk '{ printf "%.0f", $2 * 100 }' <<<"$state")
	label="Volume"
	[[ $state == *MUTED* ]] && label="Muted"
else
	value=$(brightnessctl -m | cut -d, -f4 | tr -d %)
	label="Brightness"
fi

notify-send -e -u low -t 1500 -h "string:x-dunst-stack-tag:$1" -h "int:value:$value" "$label: $value%"
