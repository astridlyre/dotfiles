#!/bin/bash
# Make a login for an online service with gowk and save it to Bitwarden (rbw), where the
# browser extension can fill it in. Asks for the domain; a copied address is offered.
# If there is a login already, it offers to make the next version, for after a leak.
# usage: new-login.sh [DOMAIN]
gowk="$HOME/.local/bin/gowk"

escape() { sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g' <<<"$1"; }
notify() { notify-send -h string:x-dunst-stack-tag:new-login "$@"; }
die() { notify -u critical -- "$1" "$(escape "${2:-}")"; exit 1; }

# https://www.example.com/signup?x=1 -> example.com
domain_of() {
	sed -E '1!d; s/^[[:space:]]+|[[:space:]]+$//g; s|^[a-zA-Z]+://||; s|[/?#].*||; s|.*@||; s|:[0-9]+$||' <<<"$1" |
		tr '[:upper:]' '[:lower:]' | sed 's/^www\.//' |
		grep -xE '([a-z0-9]([a-z0-9-]*[a-z0-9])?\.)+[a-z][a-z0-9-]*[a-z0-9]'
}

command -v rbw >/dev/null || die "rbw is not installed" "It saves logins to Bitwarden"
errors=$(mktemp -p "${XDG_RUNTIME_DIR:-/tmp}") || exit 1 # gowk's messages, never a password
trap 'rm -f "$errors"' EXIT

input=${1:-}
if [[ -z $input ]]; then
	copied=$(domain_of "$(timeout 1 wl-paste -n -t text 2>/dev/null | head -c 2000 | tr -d '\0')")
	input=$(printf '%s' "$copied" | rofi-only -dmenu -p "new login for") || exit 0
fi
[[ $input ]] || exit 0
domain=$(domain_of "$input") || die "Not a domain" "$(head -c 80 <<<"$input")"

# Asks for the master password if the vault is locked
rbw unlock || die "Bitwarden is still locked" "No login was made for $domain"
rbw sync || die "Could not reach Bitwarden" "No login was made for $domain"
vault=$(rbw list --fields name,user) || die "Could not read the vault" "No login was made for $domain"

# The login name for an entry called $1, or nothing
users_named() { awk -F'\t' -v name="$1" 'tolower($1) == tolower(name) { print $2 }' <<<"$vault"; }
in_vault() { cut -f2 <<<"$vault" | grep -qixF -- "$1"; }

# Find the first version that isn't in the vault. An address is the same every time, but
# a password never is, so the output that is kept is the one that gets saved.
existing=$(users_named "$domain")
version=1
while true; do
	((version <= 50)) || die "No free version found" "No login was made for $domain"
	made=$("$gowk" alias "$domain" --version "$version" </dev/null 2>"$errors") ||
		die "gowk failed" "$(<"$errors")"
	{ IFS= read -r login; IFS= read -r password; } <<<"$made"
	[[ $login == "Login: "?* && $password == "Password: "?* ]] ||
		die "gowk gave no login" "Nothing was saved for $domain"
	login=${login#Login: }
	password=${password#Password: }

	if in_vault "$login"; then
		existing+=$'\n'$login
		version=$((version + 1))
	elif [[ $(<"$errors") =~ Try\ --version\ ([0-9]+) ]] && ((BASH_REMATCH[1] > version)); then
		version=${BASH_REMATCH[1]} # the same address as an older version, which may have leaked
	else
		break
	fi
done
existing=$(awk 'NF && !seen[tolower($0)]++' <<<"$existing")

name=$domain
((version > 1)) && name="$domain v$version"

if [[ $existing ]]; then
	choice=$(printf '%s\n' "Keep what I have" "Make a new login: $login" |
		rofi-only -dmenu -i -no-custom -format i -p "$domain" \
			-mesg "Already in Bitwarden:
$(escape "$existing")") || exit 0
	[[ $choice == 1 ]] || exit 0
fi

# The password goes through a pipe, so that it never shows up in a list of processes
printf '%s\n' "$password" | rbw add --uri "https://$domain" -- "$name" "$login" &&
	[[ $(rbw get -- "$name" "$login") == "$password" ]] ||
	die "Login not saved" "Check $name in Bitwarden before you use it"

notify -- "Login saved to Bitwarden" "$(escape "$name
$login
$(<"$errors")")"
