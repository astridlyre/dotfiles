#!/bin/bash
# Block and unblock gowk.cc aliases. Mail to a blocked one goes to blocked@gowk.cc.
# usage: aliases.sh            menu of the aliases in Bitwarden; the blocked ones are marked
#        aliases.sh message    block the alias that the message on stdin was sent to (aerc)
gowk="$HOME/.local/bin/gowk"
address='[a-z0-9._+-]+@gowk\.cc'

escape() { sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g' <<<"$1"; }
notify() { notify-send -h string:x-dunst-stack-tag:aliases "$@"; }
die() { notify -u critical -- "$1" "$(escape "${2:-}")"; exit 1; }

errors=$(mktemp -p "${XDG_RUNTIME_DIR:-/tmp}") || exit 1
trap 'rm -f "$errors"' EXIT

# The mailboxes themselves. Blocking one would cut off everything that arrives in it.
own_addresses() {
	printf '%s\n' blocked@gowk.cc postmaster@gowk.cc
	sed 's/%40/@/g' ~/.config/aerc/accounts.conf | grep -oiE "$address" | tr '[:upper:]' '[:lower:]'
}
own=$(own_addresses)
aliases_in() { tr '[:upper:]' '[:lower:]' | grep -oE "$address" | grep -vxF -- "$own" | awk '!seen[$0]++'; }

# Run "gowk block" or "gowk unblock", and show what came of it
change() {
	local result
	notify -t 30000 -- "${1^}ing…" "$2"
	result=$("$gowk" "$1" "$2" </dev/null 2>"$errors") || die "Could not $1 $2" "$(<"$errors")"
	if [[ -s $errors ]]; then
		notify -u critical -- "$result" "$(escape "$(<"$errors")")"
	else
		notify -- "$result"
	fi
}

confirm_block() {
	local choice
	choice=$(printf '%s\n' "Cancel" "Block $1" |
		rofi-only -dmenu -i -no-custom -format i -p "block" \
			-mesg "Sign-in codes and password resets sent to this address won't reach your inbox either. If you still use the account, change its login first.") || exit 0
	[[ $choice == 1 ]] || exit 0
	change block "$1"
}

from_message() {
	local found headers
	# Only the headers, with folded lines joined. What the server wrote comes before To,
	# which is up to the sender.
	headers=$(tr -d '\r' | sed '/^$/q' | sed -E ':a; N; $!ba; s/\n[ \t]+/ /g')
	found=$({
		grep -iE '^(delivered-to|x-original-to|envelope-to|x-envelope-to):' <<<"$headers"
		grep -iE '^received:' <<<"$headers" | grep -oiE 'for <[^>]+>'
		grep -iE '^(to|cc):' <<<"$headers"
	} | aliases_in)
	[[ $found ]] || die "No alias to block" "This message wasn't sent to a gowk.cc alias"
	if [[ $found == *$'\n'* ]]; then
		found=$(rofi-only -dmenu -i -no-custom -p "block which" <<<"$found") || exit 0
	fi
	confirm_block "$found"
}

menu() {
	local vault blocked rows marked choice index typed picked
	rbw unlock || die "Bitwarden is still locked" "The list of aliases comes from there"
	vault=$(rbw list --fields user,name) || die "Could not read the vault"
	notify -e -t 30000 -- "Loading aliases…"
	blocked=$("$gowk" list </dev/null 2>"$errors") || die "Could not get the blocked aliases" "$(<"$errors")"
	notify -e -t 1 -- "Loading aliases…" "Done"

	# "alias<tab>service", blocked ones first
	rows=$({
		while IFS= read -r alias; do
			[[ $alias ]] || continue
			printf '%s\t%s\n' "$alias" "$(awk -F'\t' -v a="$alias" 'tolower($1) == tolower(a) { print $2; exit }' <<<"$vault")"
		done <<<"$blocked"
		awk -F'\t' -v OFS='\t' '{ print tolower($1), $2 }' <<<"$vault" | grep -E "^$address"$'\t' | sort -t$'\t' -k2,2f
	} | own="$own" awk -F'\t' '
		BEGIN { split(ENVIRON["own"], list, "\n"); for (i in list) seen[list[i]] = 1 }
		!seen[$1]++')
	marked=0
	[[ $blocked ]] && marked=$(cut -f1 <<<"$rows" | grep -cxF -- "$blocked")

	choice=$(awk -F'\t' -v blocked="$marked" 'NF { printf "%-28s  %s%s\n", $1, $2, (NR <= blocked ? "  (blocked)" : "") }' <<<"$rows" |
		rofi-only -dmenu -i -format 'i f' -p "aliases" $( ((marked)) && echo "-u 0-$((marked - 1))") \
			-mesg "Enter blocks an alias, or unblocks a blocked one. You can type one that isn't listed.") || exit 0
	[[ $choice =~ ^-?[0-9]+\  ]] || exit 0
	index=${choice%% *}
	typed=${choice#* }
	if ((index >= 0)); then
		picked=$(sed -n "$((index + 1))p" <<<"$rows" | cut -f1)
	else
		picked=$(aliases_in <<<"$typed" | head -1)
	fi
	[[ $picked ]] || die "Not an alias you can block" "$typed"

	if grep -qixF -- "$picked" <<<"$blocked"; then
		change unblock "$picked"
	else
		confirm_block "$picked"
	fi
}

case "${1:-}" in
"") menu ;;
message) from_message ;;
*) sed -n '3,4s/^# //p' "$0"; exit 1 ;;
esac
