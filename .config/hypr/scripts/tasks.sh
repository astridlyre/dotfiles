#!/bin/bash
# Taskwarrior pop-up with vim-style keys (fzf).
# usage: tasks.sh          open the pop-up
#        tasks.sh list|add|edit ID    used by the pop-up itself
quiet=(rc.verbose=nothing rc.confirmation=off)
tab=$'\t'

case "$1" in
list)
	# id <tab> due <tab> project <tab> description, most urgent first
	task "${quiet[@]}" status:pending export | jq -r '
		sort_by(-.urgency)[]
		| [ .id,
		    (if .due then (.due | strptime("%Y%m%dT%H%M%SZ") | mktime | strflocaltime("%a %d %b")) else "" end),
		    (.project // ""),
		    (if .start then "▶ " else "" end) + .description ]
		| map(tostring) | join("\t")' |
		awk -F'\t' '{ printf "%s\t%4s  %-10s  %-14.14s  %s\n", $1, $1, $2, $3, $4 }'
	exit
	;;
add)
	echo "New task, e.g.  Call the bank project:home due:friday   (empty = cancel)"
	read -r -e -p "> " -a words && ((${#words[@]})) && { task "${quiet[@]}" add "${words[@]}" || read -rsn1; }
	exit
	;;
edit)
	echo "Change task $2, e.g.  due:tomorrow  or new text   (empty = cancel)"
	read -r -e -p "> " -a words && ((${#words[@]})) && { task "${quiet[@]}" "$2" modify "${words[@]}" || read -rsn1; }
	exit
	;;
esac

self=$(realpath "$0")
export SHELL=/bin/bash
reload="reload('$self' list)"
nav="j,k,g,G,a,e,x,s,u,r,q"

# Starts without a search field, so letters are commands. "/" searches; Enter or Esc goes back.
"$self" list | fzf --no-input --layout=reverse --info=inline-right --delimiter="$tab" --with-nth=2 \
	--color=light,bg:#FAF2EB,fg:#1A1918,hl:#0000A6,hl+:#0000A6,fg+:#1A1918,bg+:#D4D4FA \
	--color=info:#807E79,prompt:#0000A6,pointer:#F27900,header:#595855,border:#B3B1AD,gutter:#FAF2EB \
	--header="a add   x done   s start/stop   e change   u undo   / search   r refresh   q quit" \
	--bind "j:down,k:up,g:first,G:last,q:abort,r:$reload" \
	--bind "a:execute('$self' add)+$reload" \
	--bind "e:execute('$self' edit {1})+$reload" \
	--bind "x:execute-silent(task ${quiet[*]} {1} done)+$reload" \
	--bind "s:execute-silent(task ${quiet[*]} {1} start || task ${quiet[*]} {1} stop)+$reload" \
	--bind "u:execute-silent(task ${quiet[*]} undo)+$reload" \
	--bind "/:show-input+unbind($nav,/)" \
	--bind "enter:hide-input+rebind($nav,/)" \
	--bind "esc:clear-query+hide-input+rebind($nav,/)" >/dev/null
exit 0
