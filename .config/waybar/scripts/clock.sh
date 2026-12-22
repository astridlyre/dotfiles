#!/usr/bin/env bash
# Waybar custom clock with 3 states (click to cycle):
#   0: time (15:45)
#   1: date (March 29, 2026)
#   2: both with seconds (March 29, 2026 15:45:12)

STATE_FILE="/tmp/waybar-clock-state"

# Handle click — cycle state
if [[ "$1" == "cycle" ]]; then
	state=$(cat "$STATE_FILE" 2>/dev/null || echo 0)
	echo $(((state + 1) % 3)) >"$STATE_FILE"
	exit 0
fi

state=$(cat "$STATE_FILE" 2>/dev/null || echo 0)

case "$state" in
1) text=$(date '+%B %-d, %Y') ;;
2) text=$(date '+%B %-d, %Y %H:%M:%S') ;;
*) text=$(date '+%Y-%m-%d %H:%M') ;;
esac

#!/usr/bin/env bash
# Waybar custom clock with 3 states (click to cycle):
#   0: time (15:45)
#   1: date (March 29, 2026)
#   2: both with seconds (March 29, 2026 15:45:12)

STATE_FILE="/tmp/waybar-clock-state"

# Handle click — cycle state
if [[ "$1" == "cycle" ]]; then
	state=$(cat "$STATE_FILE" 2>/dev/null || echo 0)
	echo $(((state + 1) % 3)) >"$STATE_FILE"
	exit 0
fi

state=$(cat "$STATE_FILE" 2>/dev/null || echo 0)

case "$state" in
1) text=$(date '+%B %-d, %Y') ;;
2) text=$(date '+%B %-d, %Y %H:%M:%S') ;;
*) text=$(date '+%Y-%m-%d %H:%M') ;;
esac

# Build calendar tooltip with today highlighted
header=$(date '+%A, %B %-d, %Y')
esc=$'\e'
today_open="<span color='#FAF2EB' background='#1A1918'><b>"
today_close="</b></span>"

calendar=$(
	cal -3 --color=always |
		# Bold the month names (line 1) and weekday names (line 2)
		sed '1,2s|.*|<b>&</b>|' |
		# Swap cal's own "today" colour codes for Pango markup
		sed "s|${esc}\[7m|${today_open}|; s|${esc}\[[0-9;]*m|${today_close}|" |
		# Trim trailing blank lines
		sed -e :a -e '/^[[:space:]]*$/{ $d; N; ba; }'
)

# Escape newlines for JSON
tooltip="<span size='medium'>$header</span>\\n\\n<tt><small>${calendar//$'\n'/\\n}</small></tt>"

printf '{"text": "%s", "tooltip": "%s"}\n' "$text" "$tooltip"
