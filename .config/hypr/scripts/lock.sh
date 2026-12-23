#!/bin/bash
# hypridle's lock command. Without the YubiKey, the GPG keys are locked as well, and
# they are unlocked again after the screen is.
unlock="$(dirname "$(readlink -f "$0")")/gpg-unlock.sh"

"$unlock" present || gpg-connect-agent reloadagent /bye >/dev/null
pidof hyprlock >/dev/null && exit
hyprlock && "$unlock"
