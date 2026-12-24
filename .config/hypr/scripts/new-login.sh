#!/bin/bash
# Make a login for a new online service with gowk and save it to Bitwarden (rbw), where
# the browser extension can fill it in. Asks for the domain; a copied address is offered.
# usage: new-login.sh [DOMAIN]
notify() { notify-send -h string:x-dunst-stack-tag:new-login "$@"; }
die() { notify -u critical "$@"; exit 1; }

# https://www.example.com/signup?x=1 -> example.com
domain_of() {
	sed -E '1!d; s/^[[:space:]]+|[[:space:]]+$//g; s|^[a-zA-Z]+://||; s|[/?#].*||; s|.*@||; s|:[0-9]+$||' <<<"$1" |
		tr '[:upper:]' '[:lower:]' | sed 's/^www\.//' |
		grep -xE '([a-z0-9]([a-z0-9-]*[a-z0-9])?\.)+[a-z][a-z0-9-]*[a-z0-9]'
}

command -v rbw >/dev/null || die "rbw is not installed" "It saves logins to Bitwarden"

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
names=$(rbw list --fields name) || die "Could not read the vault" "No login was made for $domain"
grep -qixF -- "$domain" <<<"$names" && die "Already in Bitwarden" "There is a login for $domain"

made=$(gowk "$domain") || die "gowk failed" "No login was made for $domain"
login=$(sed -n 's/^Login: //p' <<<"$made")
password=$(sed -n 's/^Password: //p' <<<"$made")
[[ $login && $password ]] || die "gowk gave no login" "Nothing was saved for $domain"

# The password goes through a pipe, so that it never shows up in a list of processes
printf '%s\n' "$password" | rbw add --uri "https://$domain" -- "$domain" "$login" &&
	[[ $(rbw get -- "$domain" "$login") == "$password" ]] ||
	die "Login not saved" "Check $domain in Bitwarden before you use it"

notify "Login saved to Bitwarden" "$domain
$login"
