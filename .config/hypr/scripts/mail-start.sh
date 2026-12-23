#!/bin/bash
# Open mail at login, for alerts (aerc/new-mail.sh). If the YubiKey unlocked the GPG
# keys, hide it again right away. Otherwise leave it open to ask for the passphrase.
toggle() { hyprctl dispatch 'hl.dsp.workspace.toggle_special("mail")'; }

"$(dirname "$(readlink -f "$0")")/gpg-unlock.sh"
unlocked=$?
toggle
((unlocked == 0)) || exit 0

for _ in {1..50}; do
	sleep 0.1
	if hyprctl clients -j | jq -e 'any(.[]; .class == "popup-mail")' >/dev/null; then
		toggle
		exit
	fi
done
