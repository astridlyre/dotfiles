#!/bin/bash
# Logged hours pop-up (hledger): the "hours" and "timelog" aliases in one window.
journal="${HOURS_DIR:-$HOME/Documents/finance/hours}/time.journal"
period=today

while true; do
	clear
	printf '\e[1mHours: %s\e[0m\n\n' "$period"
	hledger -f "$journal" register -p "$period"
	printf '\n\e[90ma add   t today   y yesterday   w week   m month   e edit journal   q quit\e[0m'

	read -rsn1 key || exit
	case "$key" in
	a) clear && hledger -f "$journal" add ;;
	t) period=today ;;
	y) period=yesterday ;;
	w) period="this week" ;;
	m) period="this month" ;;
	e) nvim + "$journal" ;;
	q) exit ;;
	esac
done
