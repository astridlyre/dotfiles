#!/usr/bin/env bash
#
# usage: ./packages.sh save       write the packages you installed yourself to ./installed
#        ./packages.sh install    install everything in ./installed (official repos and AUR)
#
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

case "${1:-}" in
save)
	list=$(pacman -Qqe | grep -v -- '-debug$')
	printf '%s\n' "$list" >installed
	git --no-pager diff --stat -- installed
	;;
install)
	paru -S --needed - <installed
	;;
*)
	sed -n '3,4s/^# //p' "$0"
	exit 1
	;;
esac
