#!/bin/bash
# aerc's mail-received hook: notify, and open the mail pop-up on the notification's action.
# The AERC_ variables come from the sender, so they are only ever used as plain text.
visible() { hyprctl monitors -j | jq -e 'any(.[]; .specialWorkspace.name == "special:mail")' >/dev/null; }

escape() { sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g' <<<"$1"; }

visible && exit 0 # already looking at it

choice=$(notify-send -a aerc -i mail-unread -A default=Open -- \
	"${AERC_FROM_NAME:-${AERC_FROM_ADDRESS:-New mail}}" \
	"$(escape "${AERC_SUBJECT:-(no subject)}")
$AERC_ACCOUNT")

[[ $choice == default ]] && ! visible && hyprctl dispatch 'hl.dsp.workspace.toggle_special("mail")'
exit 0
