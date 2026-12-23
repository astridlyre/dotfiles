#!/bin/bash
# Unlock the GPG keys with passphrases that only your YubiKeys can decrypt.
# Set up with gpg-unlock-setup.sh. Fails if the YubiKey is missing.
# usage: gpg-unlock.sh [present]    present: only check that the YubiKey is plugged in
dir="${XDG_DATA_HOME:-$HOME/.local/share}/gpg-unlock"

cat /sys/bus/usb/devices/*/idVendor 2>/dev/null | grep -qx 1050 || exit 1
[[ ${1:-} == present ]] && exit 0
[[ -f $dir/passphrases.age ]] || exit 1

gpgconf --kill scdaemon # it would keep the YubiKey to itself
gpgconf --launch gpg-agent || exit 1

# Use the identity of the YubiKey that is plugged in: age would wait for the others
identity=""
connected=$(age-plugin-yubikey --list 2>/dev/null | grep -oE '^age1[a-z0-9]+')
for file in "$dir"/yubikey*.txt; do
	grep -qF "${connected:-none}" "$file" && identity=$file
done
[[ $identity ]] || exit 1

# One "keygrip<tab>passphrase" per line. Only ever in a pipe, never on disk.
timeout 20 age -d -i "$identity" "$dir/passphrases.age" |
	while IFS=$'\t' read -r keygrip passphrase; do
		printf '%s' "$passphrase" | /usr/lib/gnupg/gpg-preset-passphrase --preset "$keygrip" || exit 1
	done
[[ ${PIPESTATUS[*]} == "0 0" ]]
