#!/bin/bash
# Store your GPG passphrases so that your YubiKeys can unlock them (gpg-unlock.sh).
# Run it again after changing a passphrase or adding a GPG key, and once for each
# extra YubiKey, with only that one plugged in. Every YubiKey added so far keeps working.
set -uo pipefail
dir="${XDG_DATA_HOME:-$HOME/.local/share}/gpg-unlock"
here=$(dirname "$(readlink -f "$0")")
umask 077
mkdir -p "$dir"

# The agent must accept passphrases, and keep them (its limit is two hours otherwise)
conf="${GNUPGHOME:-$HOME/.gnupg}/gpg-agent.conf"
grep -qs '^allow-preset-passphrase' "$conf" || echo allow-preset-passphrase >>"$conf"
grep -qs '^max-cache-ttl' "$conf" || echo 'max-cache-ttl 34560000' >>"$conf"
gpgconf --kill gpg-agent
gpgconf --launch gpg-agent

if (($(cat /sys/bus/usb/devices/*/idVendor 2>/dev/null | grep -cx 1050) != 1)); then
	echo "Plug in exactly one YubiKey." >&2
	exit 1
fi

connected=$(age-plugin-yubikey --list 2>/dev/null | grep -oE '^age1[a-z0-9]+')
if ! grep -qsF "${connected:-none}" "$dir"/yubikey*.txt; then
	echo "Making a key on the YubiKey. It may ask for the PIV PIN (123456 if you never set one)."
	# No touch needed: logging in already takes one
	age-plugin-yubikey --generate --name gpg-unlock --pin-policy never --touch-policy never >"$dir/new.tmp" ||
		{ rm -f "$dir/new.tmp"; exit 1; }
	mv "$dir/new.tmp" "$dir/yubikey-$(date +%s).txt"
fi

# Encrypt for every YubiKey, whichever is plugged in now
recipients=()
for file in "$dir"/yubikey*.txt; do
	recipient=$(grep -oE 'age1[a-z0-9]+' "$file" | head -1)
	[[ $recipient ]] || { echo "No recipient in $file" >&2; exit 1; }
	recipients+=(-r "$recipient")
done
echo "YubiKeys set up: $((${#recipients[@]} / 2))"

lines=""
while read -r fingerprint; do
	echo
	gpg --list-keys --keyid-format long "$fingerprint" | sed -n '1,3p'
	mapfile -t keygrips < <(gpg --list-secret-keys --with-colons --with-keygrip "$fingerprint" | awk -F: '/^grp/ { print $10 }')
	while true; do
		read -rsp "Passphrase (empty = skip this key): " passphrase </dev/tty
		echo
		[[ $passphrase ]] || break
		for keygrip in "${keygrips[@]}"; do
			printf '%s' "$passphrase" | /usr/lib/gnupg/gpg-preset-passphrase --preset "$keygrip"
		done
		if echo test | gpg --batch --pinentry-mode error --local-user "$fingerprint" --sign >/dev/null 2>&1; then
			for keygrip in "${keygrips[@]}"; do lines+="$keygrip"$'\t'"$passphrase"$'\n'; done
			echo "OK"
			break
		fi
		echo "That passphrase doesn't work, try again."
	done
done < <(gpg --list-secret-keys --with-colons | awk -F: '$1 == "sec" { ok = ($2 !~ /[rei]/) } $1 == "fpr" && ok { print $10; ok = 0 }')

[[ $lines ]] || { echo "Nothing to store."; exit 1; }
printf '%s' "$lines" | age "${recipients[@]}" -o "$dir/passphrases.tmp" || exit 1
mv "$dir/passphrases.tmp" "$dir/passphrases.age"

gpg-connect-agent reloadagent /bye >/dev/null
if "$here/gpg-unlock.sh"; then echo "Done: the YubiKey unlocks these keys."; else echo "Stored, but unlocking failed." >&2; exit 1; fi
