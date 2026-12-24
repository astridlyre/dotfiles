#!/bin/bash
# aerc's mail-received hook: notify, and open the mail pop-up on the notification's action.
# The AERC_ variables come from the sender, so they are only ever used as plain text.
visible() { hyprctl monitors -j | jq -e 'any(.[]; .specialWorkspace.name == "special:mail")' >/dev/null; }

escape() { sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g' <<<"$1"; }

codes_only=(gowk) # accounts that only notify for sign-in codes and security alerts

alert='verif(y|ication)|passcode|one-time|otp|2fa|two-factor|sign[- ]?in|log[- ]?in|password|magic link|security|new device|activate|confirm (your )?(e-?mail|account|address)'
promo='promo|discount|coupon|voucher|sale|[0-9]+ ?% off' # "code" doesn't count next to these
wanted() {
	grep -qiwE -- "$alert" <<<"$1" && return
	grep -qiwE 'codes?' <<<"$1" && ! grep -qiE -- "$promo" <<<"$1"
}
for account in "${codes_only[@]}"; do
	[[ $AERC_ACCOUNT == "$account" ]] && ! wanted "$AERC_SUBJECT" && exit 0
done

visible && exit 0 # already looking at it

choice=$(notify-send -a aerc -i mail-unread -A default=Open -- \
	"${AERC_FROM_NAME:-${AERC_FROM_ADDRESS:-New mail}}" \
	"$(escape "${AERC_SUBJECT:-(no subject)}")
$AERC_ACCOUNT")

[[ $choice == default ]] && ! visible && hyprctl dispatch 'hl.dsp.workspace.toggle_special("mail")'
exit 0
