#!/bin/bash
# usage: shot.sh area     select an area or click a window: save and copy
#        shot.sh screen   the whole focused monitor: save and copy
#        shot.sh copy     like area, but only copy
#        shot.sh text     copy the text found in an area
# The notification's action (SUPER+SHIFT+.) opens a saved screenshot for annotating.
dir="$HOME/Pictures/Screenshots"

notify() { notify-send -h string:x-dunst-stack-tag:screenshot "$@"; }

# Boxes of the windows on screen, so that a click in slurp picks a window
windows() {
	local shown
	shown=$(hyprctl monitors -j | jq -c '[.[] | .activeWorkspace.id, .specialWorkspace.id]')
	hyprctl clients -j | jq -r --argjson shown "$shown" '
		.[] | select(.workspace.id as $id | $shown | index($id))
		| "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"'
}

select_area() { windows | slurp -b '#1A191833' -c '#F27900' -B '#00000000' -w 2; }

annotate() {
	if command -v satty >/dev/null; then
		satty --filename "$1" --output-filename "${1%.png}-edited.png" --copy-command wl-copy --early-exit
	else
		imv "$1"
	fi
}

# Copy a saved screenshot and offer to annotate it
saved() {
	wl-copy --type image/png <"$1"
	[[ $(notify -i "$1" -A default=Annotate "Screenshot copied" "${1##*/}") == default ]] && annotate "$1"
}

mkdir -p "$dir"
file="$dir/$(date +%Y-%m-%d_%H%M%S).png"

case "$1" in
area)
	area=$(select_area) || exit 0
	grim -g "$area" "$file" && saved "$file"
	;;
screen)
	monitor=$(hyprctl monitors -j | jq -r '.[] | select(.focused).name')
	grim -o "$monitor" "$file" && saved "$file"
	;;
copy)
	area=$(select_area) || exit 0
	grim -g "$area" - | wl-copy --type image/png
	;;
text)
	if ! tesseract --list-langs 2>/dev/null | grep -qx "${OCR_LANG:-eng}"; then
		notify "No text recognition" "Install tesseract-data-eng"
		exit 1
	fi
	area=$(select_area) || exit 0
	# Enlarged, because tesseract is poor at reading screen-sized text
	text=$(grim -s 3 -g "$area" - | tesseract stdin stdout -l "${OCR_LANG:-eng}" 2>/dev/null | tr -d '\f')
	if [[ $text =~ [^[:space:]] ]]; then
		printf '%s' "$text" | wl-copy
		notify -e "Text copied"
	else
		notify -e "No text found"
	fi
	;;
*)
	sed -n '2,5s/^# //p' "$0"
	exit 1
	;;
esac
exit 0
